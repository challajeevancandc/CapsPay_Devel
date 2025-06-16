package com.capspay.dao.common;

import java.util.List;

import com.capspay.dto.common.NoteDto;
import com.capspay.model.common.Note;

public interface NoteDao {
	
	List<NoteDto> getNoteList(String parentTable, Integer parentKey);
	
	Note saveOrUpdateNote(Note Note);

	List<NoteDto> getHourcardNoteList (Integer parentKey);
}
