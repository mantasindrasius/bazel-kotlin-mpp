use std::collections::HashSet;
use std::ffi::{CStr, c_char};

/// # Safety
/// `text` must be a NUL-terminated string.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn count_distinct_words(text: *const c_char) -> i32 {
    let text = unsafe { CStr::from_ptr(text) }.to_string_lossy();
    let distinct: HashSet<String> = text.split_whitespace().map(str::to_lowercase).collect();
    distinct.len() as i32
}
