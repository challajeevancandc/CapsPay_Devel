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
		timecardHeaderId, updateUser, source;
	}
	
	public enum UnconsolidateParams{
		invoiceGroupIds, updateUser;
	}
	
	public enum ReOpenBatchParams{
		batchIds, updateUser;
	}

	public enum GetHireLocationsParams {
		workStartDate, scheduleOccCode, unionLocalId, projectId, projectLocationId, unionId, updateUser, source;
	}

	public enum CalculateTimecardParams {
		timecardHeaderId, updateUser, source;
	}

	public enum GetReimbursementParams {
		 searchParam, updateUser, source;
	}
	public enum GetWorkZoneWorkStatusParams {
		projectId, unionId, updateUser, source;
	}
	public enum getContractAndScheduleInformationParams {
		workStartDate, scheduleOccCode, unionLocalId, projectId, projectLocationId, unionId, updateUser, source, hireLocationId;
	}

	public enum getReportsParams {
		batchId, timecardHeaderIds, updateUser, source;
	}

	public enum GetTimecardDetailsByBatchIdParams {
		timecardHeaderId, updateUser, source;
	}

	public enum GetProjectDetailsByProjectIdParams {
		projectId, updateUser, source;
	}

	public enum tcrFileValidParams {
		source, userId, batchId,timecardHeaderId;
	}

	public enum pointZerovalidParams {
		batchId;
	}

	public enum GetClientDetailsByClientIdParams {
		clientId, updateUser, source;
	}

	public enum getContractExpenseScaleRate{
		contractId, expenseDefinitionId, source, updateUser, projectId;
	}

	public enum DeleteBatchParams {
		batchId, updateUser, source;
	}

	public enum GetProjectCoordinatorListParams {
		projectId, email, updateUser, source;
	}

	public enum AddAllLocationAsProjectLocation {
		projectId, updateUser, source, isDataMigration;
	}

	public enum ContractTypeParams {
		clientId, projectId;
	}

	public enum GetBatchDetailsByBatchIdsParams {
		batchId, updateUser, source;
	}

	public enum GetAllLocationsByParams{
		startIndex,rowCount,filter
	}

	public enum GetAllUnionsByParams{
		startIndex,rowCount,filter
	}

	public enum ClientCoordinatorOnBoardToStudioParams{
		clientId, updateUser, source, isDataMigration;
	}

	public enum HotBudgetExportParams {
		batchId,invoiceNumber,invoiceGroupId,reportFormat,userId,source;
	}

	public enum GetContractUnionListByContractId {
		contractId, userId, source;
	}

	public enum GetContractUnionScheduleListByContractUnion {
		contractUnionId, userId, source;
	}

	public enum GetContractUnionScheduleOccupationListByScheduleId {
		scheduleId, occupationCode, userId, source;
    }
	public enum ProjectParams{
		clientId,producerNumber,prodCoNumber, userId, source;
	}

	public enum GetContractByProjectId{
		projectId, userId, source;
	}

	public enum GetEmployeeDetailsById{
		ssn,eorId,employeeTypeId, userId, source;
 	}
	public enum ClientParams{
		eorId,parentClientId,clientId,searchString, userId, source;
	}

	public enum PaymentTypeParams{
		paymentTypeCode, paymentTypeDescription,userId, source;
	}

	public enum GetEorIdByClientId {
		clientId, userId, source;
	}
	public enum UserParams{
		clientId,email, userId, source;
	}


	public enum getEmployeeDeductionByEorEmployeeId{
		eorEmployeeId, userId, source;
	}

	public enum DeductionParams{
		deduction,calcBy, userId, source;
	}

	public enum GetProjectDetailsByParams {
		clientId, searchString, userId, source;
	}

	public enum GetEmployeeDataByParams {
		eorId, ssn, lastFourSsn, clientId, lastName, clientAlternateId, userId, source;
	}

	public enum GetlocationlistByParams {
		eorId, searchString, userId, source;
	}


	public enum GetOccupationListByParams{
		eorId, projectId, searchString, userId, source;
	}

	public enum CostCodeWithoutProjectParams{
		eorId,costCode,costCodeDescription,userId, source;
	}

	public enum CostCodeParams{
		projectId,costCode,costCodeDescription, userId, source;
	}

	public enum GetOccupationListByClientParentId{
		eorId,clientParentId, clientId, projectId, searchString, userId, source;
	}

	public enum ParentClientParams{
		eorId,searchString, userId, source;
	}


	public enum GetContractUnionScheduleOccupationListByPrams{
		occupationCode, occupationDescription, projectId,locationCode,zipCode,eorEmployeeId, userId, source;
	}

	public enum GetContractWorkLocationListByPrams{
		eorId, clientParentId, clientId, searchString,userId, source;
	}


	public enum ProjectLocationParams{
		projectId,searchString,userId, source;
	}


	public enum GetPaymentTypeList{
		searchString, userId, source;
	}

	public enum GetArrivalMethodDetails{
		userId, source;
	}
}
