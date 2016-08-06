package com.capspay.service.venueInterface.impl;

import java.util.Date;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.venueInterface.VenueInterfaceAuditDao;
import com.capspay.dto.venueInterface.VenueInterfaceAuditDto;
import com.capspay.model.VenueInterface.VenueInterfaceAudit;
import com.capspay.service.venueInterface.VenueInterfaceAuditService;

@Service(value = "VenueInterfaceAuditService")
@Transactional
public class VenueInterfaceAuditServiceImpl implements VenueInterfaceAuditService {
	
	@Autowired
	VenueInterfaceAuditDao venueInterfaceAuditDao;
	
	public void updateBatchStatus(VenueInterfaceAuditDto venueInterfaceAuditDto) {
		venueInterfaceAuditDto.setInterfaceBatchId(venueInterfaceAuditDto.getInterfaceBatchId() == null || venueInterfaceAuditDto.getInterfaceBatchId() == 0 ? null : venueInterfaceAuditDto.getInterfaceBatchId());
		venueInterfaceAuditDao.updateBatchStatus(venueInterfaceAuditDto);
	}
	
	public VenueInterfaceAuditDto saveOrUpdateVenueInterfaceAudit(VenueInterfaceAuditDto venueInterfaceAuditDto) {
		if(venueInterfaceAuditDto.getMessage() == null) {
			venueInterfaceAuditDto.setMessage("ERROR: NO MSG GIVEN - NOTIFY SYSTEMS ADMINISTRATION.");
		} else if (venueInterfaceAuditDto.getMessage().length() > 255) {
			venueInterfaceAuditDto.setMessage(venueInterfaceAuditDto.getMessage().substring(0, 255));
		}
		VenueInterfaceAudit venueInterfaceAudit = new VenueInterfaceAudit();
		venueInterfaceAuditDto.setCreatedDatetime(new Date());
		BeanUtils.copyProperties(venueInterfaceAuditDto, venueInterfaceAudit);
		
		venueInterfaceAudit.setInterfaceBatchId(venueInterfaceAudit.getInterfaceBatchId() == null || venueInterfaceAudit.getInterfaceBatchId() == 0 ? null : venueInterfaceAudit.getInterfaceBatchId());
		
		venueInterfaceAudit = venueInterfaceAuditDao.saveOrUpdateVenueInterfaceAudit(venueInterfaceAudit);
		BeanUtils.copyProperties(venueInterfaceAudit, venueInterfaceAuditDto);
	
		return venueInterfaceAuditDto;
	}


}
