package com.capspay.dao.common.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.common.NoteDao;
import com.capspay.dto.common.NoteDto;
import com.capspay.model.common.Note;

@Repository
public class NoteDaoImpl implements NoteDao {

	private static final Logger logger = LoggerFactory.getLogger(NoteDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<NoteDto> getNoteList(String parentTable, Integer parentKey) {
		logger.info("NoteDaoImpl -> getNoteList");
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("parentTable", parentTable);
		param.put("parentKey", parentKey);
		return sessionTemplate.selectList("noteSqlMap.getNoteList", param);
	}

	@Override
	public Note saveOrUpdateNote(Note note) {
		logger.info("NoteDaoImpl -> saveOrUpdateNote");
		note = entityManager.merge(note);
		return note;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
