package com.capspay.controller.common;

import java.util.List;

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
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.fasterxml.jackson.databind.ObjectMapper;

/**
 * @author svangara
 *
 */
@RestController
public class NoteController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(NoteController.class);
	
	@Autowired
	private NoteService noteService;
	@Autowired
	EorEmployeeService eorEmployeeService;

	@RequestMapping(value = "/noteController/getNoteList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<NoteDto> getNoteList(String parentTable, Integer parentKey) throws Exception {
		logger.info("NoteController -> getNoteList");
		parentTable = escapeHtml(parentTable);
		List<NoteDto> notesList =  noteService.getNoteList(parentTable, parentKey);
		return notesList;
	}

	@RequestMapping(value = "/noteController/saveOrUpdateNote", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    NoteDto saveOrUpdateNote(@RequestBody NoteDto noteDto) throws Exception {
		if(CommonUtil.nullCheck(noteDto.getUpdateUser()) != 0){
		  String eorData=ApplicationConstants.EMPTY_STRING;
		  NoteDto eorDataObj = noteDto;
		  ObjectMapper mapper = new ObjectMapper();
		  eorData=mapper.writeValueAsString(eorDataObj);
		  Integer isValidUser=this.eorEmployeeService.getValidUserAccess(eorData,ApplicationConstants.NOTE_TAB);
		  if(isValidUser == 0){
			 throw new Exception(ApplicationConstants.INVALIDUSERACCESS);
		  }		  	
		}
		logger.info("NoteController -> saveOrUpdateNote");
		noteDto = encodeClass(NoteDto.class, noteDto);
		noteDto = noteService.saveOrUpdateNote(noteDto);
		return noteDto;
    }
	
	public void setNoteService(NoteService noteService) {
		this.noteService = noteService;
	}	
}