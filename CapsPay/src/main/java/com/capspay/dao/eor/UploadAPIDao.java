package com.capspay.dao.eor;

import com.capspay.model.gtn.UploadFileDetails;
import com.capspay.quartz.schedule.UploadFileDetailsDto;

public interface UploadAPIDao {

	public Integer updateUploadFileScanStaus(UploadFileDetailsDto uploadFileDetailsDto);

	UploadFileDetails saveUploadFileDetails(UploadFileDetails uploadFileDetails);	
	
}