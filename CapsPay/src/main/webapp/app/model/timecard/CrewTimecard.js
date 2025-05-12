/**
 * HourTimecard model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.timecard.CrewTimecard', {
	extend : 'Ext.data.Model',
	fields : [
	// timecard header information
	{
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
		name : 'projectEmployeeId',
		type : 'int'
	}, {
		name : 'employeeTypeId',
		type : 'int'
	}, {
		name : 'startOfWeek',
		type : 'string'
	}, {
		name : 'locationId',
		type : 'int'
	}, {
		name : 'projectLocationId',
		type : 'int'
	}, {
		name : 'workLocation',
		type : 'int'
	}, {
		name : 'unionLocalId',
		type : 'int'
	}, {
		name : 'unionLocal',
		type : 'string'
	}, {
		name : 'occupationId',
		type : 'int'
	}, {
		name : 'jobTitle',
		type : 'string'
	}, {
		name : 'taxFrequency',
		type : 'string'
	}, {
		name : 'clientProductionJobNumberId',
		type : 'int'
	}, {
		name : 'productionJobNumber',
		type : 'string'
	}, {
		name : 'negotiationRate',
		type : 'float'
	}, {
		name : 'rateUnit',
		type : 'string'
	}, {
		name : 'guaranteeHours',
		type : 'float'
	}, {
		name : 'hourlyRate',
		type : 'float'
	}, {
		name : 'isPayPremiumOt',
		type : 'int'
	}, {
		name : 'scaleOtRate',
		type : 'float'
	}, {
		name : 'guaranteeDays',
		type : 'int'
	}, {
		name : 'isAllowPartialWorkWeek',
		type : 'int'
	}, {
		name : 'isCfwtExempt',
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
		name : 'hireLocationId',
		type : 'int'
	}, {
		name : 'dayOverride',
		type : 'float'
	},
	// batch information
	{
		name : 'batchId',
		type : 'int'
	}, {
		name : 'batchType',
		type : 'string'
	}, {
		name : 'batchStatus',
		type : 'string'
	}, {
		name : 'workStartDate',
		type : 'string'
	}, {
		name : 'timecardSOW',
		type : 'string'
	}, {
		name : 'defaultWorkZone',
		type : 'string'
	}, {
		name : 'isAllowWalkingMeals',
		type : 'int'
	}, {
		name : 'isSuppressRegPay',
		type : 'int'
	}, {
		name : 'isTravelAtOTPremRate',
		type : 'int'
	}, {
		name : 'isDefaultOnProd',
		type : 'int'
	}, {
		name : 'isWaiveMp',
		type : 'int'
	}, {
		name : 'isIgnorePremiumOT',
		type : 'int'
	}, {
		name : 'isAllowPremiumOT',
		type : 'int'
	}, {
		name : 'contractType',
		type : 'string'
	}, {
		name : 'amDepartment',
		type : 'string'
	}, {
		name : 'isOptionToWaiveMp',
		type : 'int'
	}, {
		name : 'isForceToZeroScale',
		type : 'int'
	}, {
		name : 'isUnlockCommOccPayRates',
		type : 'int'
	}, {
		name : 'isUseCostcodeMapping',
		type : 'int'
	}, {
		name : 'startOfProducersWeek',
		type : 'string'
	}, {
		name : 'isOnProducerWeek',
		type : 'int'
	},

	// Employee information
	{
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
		name : 'dueDate',
		type : 'string'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'string'
	}, {
		name : 'isCorp',
		type : 'int'
	}, {
		name : 'prodFeeCap',
		type : 'float'
	}, {
		name : 'distantProdFeeCap',
		type : 'float'
	}, {
		name : 'prodFeeUnits',
		type : 'string'			
	}, {
		name : 'isHomeState',
		type : 'int'
	}, {
		name : 'isHomeStateExpense',
		type : 'int'
	}, {
		name : 'roundedGross',
		type : 'float'
	}, {
		name: 'source',
		type: 'string'
	}, {
		name: 'updateDatetime',
		type: 'string'
	}, {
		name: 'tenantId',
		type: 'int'
	},
	{
		name: 'clientEmployeeAlternateID',
		type: 'string'
	}]
});