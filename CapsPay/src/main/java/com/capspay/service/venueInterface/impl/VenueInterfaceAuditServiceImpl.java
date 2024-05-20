package com.capspay.service.venueInterface.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.venueInterface.VenueInterfaceAuditDao;
import com.capspay.dto.venueInterface.VenueInterfaceAuditDto;
import com.capspay.model.VenueInterface.VenueInterfaceAudit;
import com.capspay.service.venueInterface.VenueInterfaceAuditService;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;

@Service(value = "VenueInterfaceAuditService")
@Transactional
public class VenueInterfaceAuditServiceImpl implements VenueInterfaceAuditService {
	
	@Autowired
	VenueInterfaceAuditDao venueInterfaceAuditDao;

	@Autowired
	private CommonDao commonDao;
	
	public void updateBatchStatus(VenueInterfaceAuditDto venueInterfaceAuditDto) {
		
		if (venueInterfaceAuditDto.getInterfaceBatchId() == null || venueInterfaceAuditDto.getInterfaceBatchId() == 0) {
			venueInterfaceAuditDto.setInterfaceBatchId(null);
		}
		venueInterfaceAuditDao.updateBatchStatus(venueInterfaceAuditDto);
	}
	
	public VenueInterfaceAuditDto saveOrUpdateVenueInterfaceAudit(VenueInterfaceAuditDto venueInterfaceAuditDto) {
		if(venueInterfaceAuditDto.getMessage() == null) {
			venueInterfaceAuditDto.setMessage("ERROR: NO MSG GIVEN - NOTIFY SYSTEMS ADMINISTRATION.");
			commonDao.saveAPILog("saveOrUpdateVenueInterfaceAudit", "when venueInterfaceAuditDto.getMessage() is null", "ERROR: NO MSG GIVEN - NOTIFY SYSTEMS ADMINISTRATION.",null);
		} else if (venueInterfaceAuditDto.getMessage().length() > 255) {
			venueInterfaceAuditDto.setMessage(venueInterfaceAuditDto.getMessage().substring(0, 255));
		}
		VenueInterfaceAudit venueInterfaceAudit = new VenueInterfaceAudit();
		venueInterfaceAuditDto.setCreatedDatetime(new Date());
		BeanUtils.copyProperties(venueInterfaceAuditDto, venueInterfaceAudit);

		if (venueInterfaceAudit.getInterfaceBatchId() == null || venueInterfaceAudit.getInterfaceBatchId() == 0) {
			venueInterfaceAudit.setInterfaceBatchId(null);
		}
		
		venueInterfaceAudit = venueInterfaceAuditDao.saveOrUpdateVenueInterfaceAudit(venueInterfaceAudit);
		BeanUtils.copyProperties(venueInterfaceAudit, venueInterfaceAuditDto);
	
		return venueInterfaceAuditDto;
	}


}
