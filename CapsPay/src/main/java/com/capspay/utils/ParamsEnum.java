package com.capspay.utils;

public enum ParamsEnum {
	;
	public	enum MoveTimecardsParams {
		timecardHeaderIds, sourceBatchId, targetBatchId, updateUser, source;
	}

	public enum DeleteTimecardsParams {
		timecardHeaderIds, batchId, updateUser, source;
	}

	public enum GetTimecardDetailsParams {
		batchId, timecardHeaderId, updateUser, source;
	}
	
	public enum UnconsolidateParams{
		invoiceGroupIds, updateUser;
	}
	
	public enum ReOpenBatchParams{
		batchIds, updateUser;
	}

	public enum GetHireLocationsParams {
		projectId, unionId, locationId, updateUser, source;
	}

	public enum CalculateTimecardParams {
		batchId, timecardHeaderIds, updateUser, source;
	}

	public enum GetReimbursementParams {
		 searchParam, updateUser, source;
	}
	public enum GetWorkZoneWorkStatusParams {
		projectId, unionId, updateUser, source;
	}
	public enum getContractAndScheduleInformationParams {
		workStartDate, hireLocationId, scheduleOccCode, unionLocalId, projectId, locationId, unionId, updateUser, source;
	}

}
