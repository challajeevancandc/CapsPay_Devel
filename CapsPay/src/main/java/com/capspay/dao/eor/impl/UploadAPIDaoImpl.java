package com.capspay.dao.eor.impl;

import java.util.HashMap;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.UploadAPIDao;
import com.capspay.model.gtn.UploadFileDetails;
import com.capspay.quartz.schedule.UploadFileDetailsDto;

@Repository
@Transactional
public class UploadAPIDaoImpl implements UploadAPIDao {
	
	private static final Logger logger = LoggerFactory.getLogger(UploadAPIDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public UploadFileDetails saveUploadFileDetails(UploadFileDetails uploadFileDetails) {
		logger.info("UploadAPIDaoImpl -> saveUploadFileDetails");
		uploadFileDetails = entityManager.merge(uploadFileDetails);
		return uploadFileDetails;
	}

	@Override
	public Integer updateUploadFileScanStaus(UploadFileDetailsDto uploadFileDetailsDto) {
		logger.info("UploadAPIDaoImpl -> updateUploadFileScanStaus");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("fileScanStatus", uploadFileDetailsDto.getFileScanStatus());
		params.put("metaDefender", uploadFileDetailsDto.getMetaDefender());
		params.put("blockedCode", uploadFileDetailsDto.getBlockedCode());
		params.put("blockedReason", uploadFileDetailsDto.getBlockedReason());
		params.put("updatedBy", uploadFileDetailsDto.getUpdatedBy());
		params.put("fileReferenceId", uploadFileDetailsDto.getFileReferenceId());
		return sessionTemplate.update("uploadAPISqlMap.updateUploadFileScanStaus", params);
	}
	
}