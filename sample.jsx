import React, { useState, useEffect, useRef } from "react";
import "./App.css";

function App() {
  const [notes, setNotes] = useState([]);
  const [input, setInput] = useState("");
  const [editId, setEditId] = useState(null);

  const inputRef = useRef(null);

  // Load notes from localStorage
  useEffect(() => {
    const savedNotes = JSON.parse(localStorage.getItem("notes")) || [];
    setNotes(savedNotes);
  }, []);

  // Save notes to localStorage
  useEffect(() => {
    localStorage.setItem("notes", JSON.stringify(notes));
  }, [notes]);

  const handleAddNote = () => {
    if (input.trim() === "") return;

    if (editId) {
      const updatedNotes = notes.map((note) =>
        note.id === editId ? { ...note, text: input } : note
      );
      setNotes(updatedNotes);
      setEditId(null);
    } else {
      const newNote = {
        id: Date.now(),
        text: input,
      };
      setNotes([...notes, newNote]);
    }

    setInput("");
    inputRef.current.focus();
  };

  const handleEdit = (note) => {
    setInput(note.text);
    setEditId(note.id);
    inputRef.current.focus();
  };

  const handleDelete = (id) => {
    const filteredNotes = notes.filter((note) => note.id !== id);
    setNotes(filteredNotes);
  };

  return (
    <div className="container">
      <h1>📝 Notes App</h1>

      <div className="input-container">
        <input
          ref={inputRef}
          type="text"
          placeholder="Enter your note..."
          value={input}
          onChange={(e) => setInput(e.target.value)}
        />

        <button onClick={handleAddNote}>
          {editId ? "Update" : "Add"}
        </button>
      </div>

      <div className="notes-list">
        {notes.length === 0 ? (
          <p className="empty">No notes available</p>
        ) : (
          notes.map((note) => (
            <div className="note-card" key={note.id}>
              <p>{note.text}</p>

              <div className="btn-group">
                <button
                  className="edit-btn"
                  onClick={() => handleEdit(note)}
                >
                  Edit
                </button>

                <button
                  className="delete-btn"
                  onClick={() => handleDelete(note.id)}
                >
                  Delete
                </button>
              </div>
            </div>
          ))
        )}
      </div>
    </div>
  );
}

export default App;