module notes::text;
use std::string::String;

// ==== Text Types ====
// const TEXT: u8 = 0;

// I had the option to place data type in the object or use as phatom.

public struct Plain has store, drop {}
public struct Encrypted has store, drop {}

public struct PlainBlob has store, drop {}
public struct EncryptedBlob has store, drop {}

public struct Text<phantom T> has store, drop {
    value: String,
}

public fun create<T>(value: String): Text<T> {
    Text {
        value
    }
}

public fun edit<T>(text: &mut Text<T>, value: String) {
    text.value = value;
}
