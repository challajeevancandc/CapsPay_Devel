package com.capspay.service.common.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.common.NoteDao;
import com.capspay.dto.common.NoteDto;
import com.capspay.model.common.Note;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.common.NoteService;

@Service (value = "noteService")
public class NoteServiceImpl extends ConcurrencyControllServiceUtility implements NoteService {

	private static final Logger logger = LoggerFactory.getLogger(NoteServiceImpl.class);
	
	@Autowired
	NoteDao noteDao;
	
	@Override
	public List<NoteDto> getNoteList(String parentTable, Integer parentKey) throws Exception {
		logger.info("NoteServiceImpl -> getNoteList");
		try {
			
			return noteDao.getNoteList(parentTable, parentKey);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public NoteDto saveOrUpdateNote(NoteDto noteDto) throws Exception {
		logger.info("NoteImpl -> saveOrUpdateNote");
		try {
			Note note = new Note();
			// Concurrency Control
			if (noteDto.getTextId() != null && noteDto.getTextId() > 0) {
				note = getEntityById(Note.class, noteDto.getTextId());
				checkConcurrencyControl(note.getUpdateCount(), noteDto.getUpdateCount());
			}
			// Save/Update/Delete
			BeanUtils.copyProperties(noteDto, note);
			if (noteDto.getTextId() == null || noteDto.getTextId() < 1) {
				note.setTextId(null);
				note.setUpdateCount(0);
			} else {
				note.setUpdateCount(noteDto.getUpdateCount() + 1);
			}
			note.setUpdateDatetime(new Date());
			note = this.noteDao.saveOrUpdateNote(note);
			BeanUtils.copyProperties(note, noteDto);
			return noteDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	public void setNoteDao(NoteDao noteDao) {
		this.noteDao = noteDao;
	}

}
