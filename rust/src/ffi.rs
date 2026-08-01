use std::{
    ffi::{CStr, CString, c_char},
    panic::{AssertUnwindSafe, catch_unwind},
};

use serde::Serialize;
use tokio::runtime::Builder;

use crate::{DnsProbeError, DnsProbeRequest, DnsProbeResult, probe_dns};

#[derive(Debug, Serialize)]
struct FfiError {
    code: String,
    message: String,
}

#[derive(Debug, Serialize)]
struct FfiEnvelope {
    ok: bool,
    result: Option<DnsProbeResult>,
    error: Option<FfiError>,
}

impl FfiEnvelope {
    fn success(result: DnsProbeResult) -> Self {
        Self {
            ok: true,
            result: Some(result),
            error: None,
        }
    }

    fn failure(code: impl Into<String>, message: impl Into<String>) -> Self {
        Self {
            ok: false,
            result: None,
            error: Some(FfiError {
                code: code.into(),
                message: message.into(),
            }),
        }
    }

    fn from_probe_error(error: DnsProbeError) -> Self {
        Self::failure(error.code(), error.to_string())
    }
}

/// Probe one endpoint from a UTF-8 JSON request and return an owned UTF-8 JSON
/// response. The caller must release the returned pointer with
/// [`dns_checker_string_free`].
///
/// The exported boundary never lets a Rust panic cross into Dart/FFI.
#[unsafe(no_mangle)]
pub extern "C" fn dns_checker_probe_json(input: *const c_char) -> *mut c_char {
    let envelope = catch_unwind(AssertUnwindSafe(|| handle_json(input)))
        .unwrap_or_else(|_| FfiEnvelope::failure("internal_error", "native probe panicked"));
    encode_envelope(envelope)
}

/// Releases a string returned by [`dns_checker_probe_json`].
///
/// # Safety
/// `value` must be null or a pointer returned by `dns_checker_probe_json` that
/// has not already been released.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn dns_checker_string_free(value: *mut c_char) {
    if !value.is_null() {
        // SAFETY: documented preconditions ensure this allocation came from CString::into_raw.
        unsafe { drop(CString::from_raw(value)) };
    }
}

fn handle_json(input: *const c_char) -> FfiEnvelope {
    if input.is_null() {
        return FfiEnvelope::failure("invalid_json", "request JSON pointer was null");
    }

    // SAFETY: input is checked for null above and the C ABI requires a NUL-terminated string.
    let input = unsafe { CStr::from_ptr(input) };
    let input = match input.to_str() {
        Ok(input) => input,
        Err(_) => return FfiEnvelope::failure("invalid_json", "request JSON was not valid UTF-8"),
    };
    let request = match serde_json::from_str::<DnsProbeRequest>(input) {
        Ok(request) => request,
        Err(error) => return FfiEnvelope::failure("invalid_json", error.to_string()),
    };

    let runtime = match Builder::new_current_thread().enable_all().build() {
        Ok(runtime) => runtime,
        Err(error) => return FfiEnvelope::failure("runtime_init_failed", error.to_string()),
    };

    match runtime.block_on(probe_dns(request)) {
        Ok(result) => FfiEnvelope::success(result),
        Err(error) => FfiEnvelope::from_probe_error(error),
    }
}

fn encode_envelope(envelope: FfiEnvelope) -> *mut c_char {
    let json = serde_json::to_string(&envelope).unwrap_or_else(|_| {
        r#"{"ok":false,"result":null,"error":{"code":"serialization_error","message":"could not serialize native result"}}"#.into()
    });

    CString::new(json)
        .unwrap_or_else(|_| CString::new("{\"ok\":false}").expect("static JSON has no NUL"))
        .into_raw()
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::ffi::CString;

    #[test]
    fn malformed_json_returns_a_structured_error() {
        let request = CString::new("not json").expect("no NUL");
        let response = handle_json(request.as_ptr());
        assert!(!response.ok);
        assert_eq!(response.error.expect("error").code, "invalid_json");
    }

    #[test]
    fn null_pointer_returns_a_structured_error() {
        let response = handle_json(std::ptr::null());
        assert!(!response.ok);
        assert_eq!(response.error.expect("error").code, "invalid_json");
    }
}
