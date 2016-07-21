package com.capspay.dto.venueInterface;

import java.io.Serializable;
import java.util.List;

import com.capspay.dto.client.ClientDto;
import com.capspay.dto.client.ProjectDto;

public class VenueInterfaceJobDto implements Serializable {

	private static final long serialVersionUID = 7959640490106356712L;
	
	private VenueInterfaceBatchDto venueBatch;
	private List<VenueInterfaceEmployeeDto> venueEmployeeList;
	private List<VenueInterfaceTimecardDto> venueTimecardList;
	private ClientDto clientRow;
	private ProjectDto projectRow;
	
	public VenueInterfaceBatchDto getVenueBatch() {
		return venueBatch;
	}
	public void setVenueBatch(VenueInterfaceBatchDto venueBatch) {
		this.venueBatch = venueBatch;
	}
	public List<VenueInterfaceEmployeeDto> getVenueEmployeeList() {
		return venueEmployeeList;
	}
	public void setVenueEmployeeList(
			List<VenueInterfaceEmployeeDto> venueEmployeeList) {
		this.venueEmployeeList = venueEmployeeList;
	}
	public List<VenueInterfaceTimecardDto> getVenueTimecardList() {
		return venueTimecardList;
	}
	public void setVenueTimecardList(
			List<VenueInterfaceTimecardDto> venueTimecardList) {
		this.venueTimecardList = venueTimecardList;
	}
	public ClientDto getClientRow() {
		return clientRow;
	}
	public void setClientRow(ClientDto clientRow) {
		this.clientRow = clientRow;
	}
	public ProjectDto getProjectRow() {
		return projectRow;
	}
	public void setProjectRow(ProjectDto projectRow) {
		this.projectRow = projectRow;
	}

	
}
