use std::ffi::{CStr, c_char};
use std::sync::Mutex;

static FORMATS: Mutex<Vec<&'static CStr>> = Mutex::new(Vec::new());

ctor::declarative::ctor! {
    #[ctor(unsafe)]
    fn register_text() {
        FORMATS.lock().unwrap().push(c"text");
    }
}

ctor::declarative::ctor! {
    #[ctor(unsafe)]
    fn register_json() {
        FORMATS.lock().unwrap().push(c"json");
    }
}

#[unsafe(no_mangle)]
pub extern "C" fn format_count() -> i32 {
    FORMATS.lock().unwrap().len() as i32
}

#[unsafe(no_mangle)]
pub extern "C" fn format_name(index: i32) -> *const c_char {
    FORMATS.lock().unwrap()[index as usize].as_ptr()
}
