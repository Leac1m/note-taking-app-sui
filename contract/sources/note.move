module notes::note;
use std::string::String;
use sui::clock::Clock;

use notes::text::{Self as txt, Text};

public struct Note<T: store + drop> has key, store {
    id: UID,
    title: String,
    content: T,
    timestamp: u64,
    owner: address
}


public fun create_text<T>(title: String, value: String, clock: &Clock, ctx: &mut TxContext): Note<Text<T>> {
    let content = txt::create<T>(value);

    Note {
        id: object::new(ctx),
        title,
        content,
        timestamp: clock.timestamp_ms(),
        owner: ctx.sender()
    }
}

public fun edit_text<T>(
    note: &mut Note<Text<T>>,
    value: String,
    clock: &Clock
    ) {
    txt::edit<T>(&mut note.content, value);
    note.timestamp = clock.timestamp_ms();
}

public fun delete<T: store + drop>(note: Note<T>) {
    let Note { id, .. } = note;

    id.delete();
}

public fun id<T: store + drop>(note: &Note<T>): ID {
    object::id(note)
}