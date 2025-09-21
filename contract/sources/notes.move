module notes::notes;
use sui::package;
use sui::display;
use std::string::String;
use sui::dynamic_object_field as dof;
use sui::clock::Clock;

use notes::text::{ Text, Plain }; //  Self as txt, 
use notes::note::{ Self as nt, Note };


public struct NOTES has drop {}

public struct NoteBook has key, store {
    id: UID,
    nouce: String,
}

fun init(otw: NOTES, ctx: &mut TxContext) {
    let publisher = package::claim(otw, ctx);
    let mut notebook_display = display::new<NoteBook>(&publisher, ctx);
    let mut note_display = display::new<Note<Text<Plain>>>(&publisher, ctx);

    note_display.add(
        b"name".to_string(),
        b"Note Page".to_string()
    );

    note_display.add(
        b"description".to_string(),
        b"A page in a notebook".to_string()
    );

    

    notebook_display.add(
        b"name".to_string(),
        b"Note Book".to_string()
    );

    notebook_display.add(
        b"description".to_string(),
        b"NoteBook for storing Notes".to_string()
    );

    note_display.update_version();
    notebook_display.update_version();

    transfer::public_transfer(note_display, ctx.sender());
    transfer::public_transfer(notebook_display, ctx.sender());

    transfer::public_transfer(publisher, ctx.sender());
}

public fun new(nouce: String, ctx: &mut TxContext): NoteBook {
    NoteBook {
        id: object::new(ctx),
        nouce
    }
}

public fun add_text<T>(
    notebook: &mut NoteBook,
    title: String,
    content: String,
    clock: &Clock,
    ctx: &mut TxContext
) {
    let note = nt::create_text<T>(title, content, clock, ctx);

    dof::add(
        &mut notebook.id,
        note.id(),
        note,
    );
}

public fun edit_text<T: store + drop>(
    note: &mut Note<Text<T>>,
    content: String,
    clock: &Clock
){
    nt::edit_text<T>(note, content, clock);
}

public fun delete_text<T: store + drop>(
    notebook: &mut NoteBook,
    note_id: ID
) {
    assert!(dof::exists_(&notebook.id, note_id), 0);
    
    let note: Note<Text<T>> = dof::remove(&mut notebook.id, note_id);

    note.delete();
}

