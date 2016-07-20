package com.capspay.dao.venueInterface;

import com.capspay.dto.venueInterface.VenueInterfaceAuditDto;
import com.capspay.model.VenueInterface.VenueInterfaceAudit;

public interface VenueInterfaceAuditDao {

	VenueInterfaceAudit saveOrUpdateVenueInterfaceAudit(VenueInterfaceAudit venueInterfaceAudit);
	
	public void updateBatchStatus(VenueInterfaceAuditDto venueInterfaceAuditDto);
}
