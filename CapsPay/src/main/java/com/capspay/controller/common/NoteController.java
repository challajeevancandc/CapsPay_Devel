package com.capspay.controller.common;

import java.util.ArrayList;
import java.util.List;

import org.apache.commons.lang.StringEscapeUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.common.NoteDto;
import com.capspay.service.common.NoteService;
import com.capspay.utils.StringUtils;
import com.itextpdf.text.pdf.PdfStructTreeController.returnType;


/**
 * @author svangara
 *
 */
@RestController
public class NoteController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(NoteController.class);
	
	@Autowired
	private NoteService noteService;

	@RequestMapping(value = "/noteController/getNoteList", method = RequestMethod.GET)
	public @ResponseBody
	List<NoteDto> getNoteList(String parentTable, Integer parentKey) throws Exception {
		logger.info("NoteController -> getNoteList");
		List<NoteDto> notesList =  noteService.getNoteList(parentTable, parentKey);
		List<NoteDto> decodeNotesList  = new ArrayList<NoteDto>();
		for (NoteDto noteDto : notesList) {
			noteDto.setNote(StringEscapeUtils.unescapeHtml(noteDto.getNote()));
			decodeNotesList.add(noteDto);
		}
		return decodeNotesList;
	}

	@RequestMapping(value = "/noteController/saveOrUpdateNote", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    NoteDto saveOrUpdateNote(@RequestBody NoteDto noteDto) throws Exception {
		logger.info("NoteController -> saveOrUpdateNote");
		noteDto = encodeClass(NoteDto.class, noteDto);
		noteDto = noteService.saveOrUpdateNote(noteDto);
		return noteDto;
    }
	
	public void setNoteService(NoteService noteService) {
		this.noteService = noteService;
	}
	
}
