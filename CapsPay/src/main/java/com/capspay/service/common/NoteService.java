package com.capspay.service.common;

import java.util.List;

import com.capspay.dto.common.NoteDto;

public interface NoteService {

	List<NoteDto> getNoteList(String parentTable, Integer parentKey) throws Exception;

	NoteDto saveOrUpdateNote(NoteDto noteDto) throws Exception;
}
