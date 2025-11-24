/**
 * HourTimecard model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.timecard.HourTimecard', {
	extend : 'Ext.data.Model',
	fields : [{
		name : 'timecardHeaderId',
		type : 'int'
	}, {
		name : 'eorId',
		type : 'int'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'clientType',
		type : 'string'
	}, {
		name : 'projectId',
		type : 'int'
	}, {
		name : 'projectName',
		type : 'string'
	}, {
		name : 'batchId',
		type : 'int'
	}, {
		name : 'batchType',
		type : 'string'
	}, {
		name : 'projectEmployeeId',
		type : 'int'
	}, {
		name : 'checkMemo',
		type : 'string'
	}, {
		name : 'employeeTypeId',
		type : 'int'
	}, {
		name : 'flagged',
		type : 'int'
	}, {
		name : 'clientEmployeeId',
		type : 'int'
	}, {
		name : 'contractId',
		type : 'int'
	}, {
		name : 'contractType',
		type : 'string'
	}, {
		name : 'contractName',
		type : 'string'
	}, {
		name : 'contractUnionId',
		type : 'int'
	}, {
		name : 'unionId',
		type : 'string'
	}, {
		name : 'contractUnionScheduleId',
		type : 'int'
	}, {
		name : 'contractUnionScheduleOccupationId',
		type : 'int'
	}, {
		name : 'occupationCode',
		type : 'string'
	}, {
		name : 'occupationDescription',
		type : 'string'
	}, {
		name : 'wcompTypeCode',
		type : 'string'
	}, {
		name : 'lastName',
		type : 'string'
	}, {
		name : 'firstName',
		type : 'string'
	}, {
		name : 'ssn',
		type : 'string'
	}, {
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'fullAddress',
		type : 'string'
	}, {
		name : 'employeeTypeName',
		type : 'string'
	}, {
		name : 'corporationName',
		type : 'string'
	}, {
		name : 'payRate',
		type : 'float'
	}, {
		name : 'rateUnits',
		type : 'string'
	}, {
		name : 'hourlyPayRate',
		type : 'float'
	}, {
		name : 'isPayPremiumOT',
		type : 'int'
	}, {
		name : 'otPremiumBasedOn',
		type : 'float'
	}, {
		name : 'hourlyOTRate',
		type : 'float'
	}, {
		name : 'projectLocationId',
		type : 'int'
	}, {
		name : 'timecardType',
		type : 'string'
	}, {
		name : 'prevTimecardType',
		type : 'string'
	}, {
		name : 'workStartWeek',
		type : 'string'
	}, {
		name : 'dueDate',
		type : 'string'
	}, {
		name : 'clientProductionJobNumberId',
		type : 'int'
	}, {
		name : 'productionJobNumberDescription',
		type : 'string'
	}, {
		name : 'batchStatus',
		type : 'string'
	}, {
		name : 'isCwftExempt',
		type : 'int'
	}, {
		name : 'isCfwtExemptForBatch',
		type : 'int'
	}, {
		name : 'isSickTimeAccrual',
		type : 'int'
	}, {
		name : 'isSickTimeAccrualForProject',
		type : 'int'
	}, {
		name : 'isVacationAccrual',
		type : 'int'
	}, {
		name : 'isNegativeAdjustment',
		type : 'int'
	}, {
		name : 'expenseLocation',
		type : 'string'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'string'
	}, {
		name : 'projectLocationId',
		type : 'int'
	}, {
		name : 'homeDivision',
		type : 'string'
	}, {
		name : 'isCorp',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'isHomeState',
		type : 'int'
	}, {
		name:'agentName',
		type:'string'
	}, {
		name:'agentAddress',
		type:'string'
	}, {
		name : 'mp1Units',
		type : 'int'
	}, {
		name : 'mp2Units',
		type : 'int'
	}, {
		name:'isDispalyMP',
		type:'int'
	}, {
		name:'clientEmployeeAlternateID',
		type:'int'
	}, {
		name:'isAutoDeductionDefault',
		type:'int'
	}]

});