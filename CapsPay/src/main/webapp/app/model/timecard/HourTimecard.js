/**
 * HourTimecard model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.timecard.HourTimecard', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'startOfWeek',
		type : 'string'
	},{
		name : 'workStartDate',
		type : 'string'
	}, {
		name : 'workEndDate',
		type : 'string'
	}, {
		name : 'paycardGrossId',
		type : 'int'
	}, {
		name : 'batchId',
		type : 'int'
	}, {
		name : 'batchType',
		type : 'string'
	}, {
		name : 'paycardId',
		type : 'int'
	}, {
		name : 'timecardDayId',
		type : 'int'
	}, {
		name : 'timecardGrossId',
		type : 'int'
	}, {
		name : 'timecardExpenseId',
		type : 'int'
	}, {
		name : 'timecardOtherPayId',
		type : 'int'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'projectId',
		type : 'int'
	}, {
		name : 'projectEmployeeId',
		type : 'int'
	}, {
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'workLocation',
		type : 'string'
	}, {
		name : 'workState',
		type : 'string'
	}, {
		name : 'geocode',
		type : 'string'
	}, {
		name : 'locationId',
		type : 'int'
	}, {
		name : 'projectLocationId',
		type : 'int'
	}, {
		name : 'isSickTimeAccrual',
		type : 'int'
	}, {
		name : 'isVacationAccrual',
		type : 'int'
	}, {
		name : 'timecardHeaderId',
		type : 'int'
	}, {
		name : 'multiplier',
		defaultValue : 100,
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
		name : 'isHideRate',
		type : 'int'
	}, {
		name : 'isOverrideSickTimeHours',
		type : 'int'
	}, {
		name : 'calculateRate',
		type : 'float'
	}, {
		name : 'payRate',
		type : 'float'
	}, {
		name : 'hourlyPayRate',
		type : 'float'
	}, {
		name : 'hourlyOTRate',
		type : 'float'
	}, {
		name : 'guaranteeHours',
		type : 'float'
	}, {
		name : 'amPayCode',
		type : 'string'
	}, {
		name : 'payUnits',
		type : 'float'
	}, {
		name : 'rateUnits',
		defaultValue : 'H',
		type : 'string'
	},
	 {
		name : 'payTypeId',
		type : 'int'
	},
	{
		name : 'payType',
		type : 'string'
	}, {
		name : 'payTypeDescription',
		type : 'string'
	}, {
		name : 'scale',
		type : 'float'
	}, {
		name : 'payAmount',
		type : 'float'
	}, {
		name : 'isOverrideAmount',
		type : 'int'
	}, {
		name : 'pensionHours',
		type : 'float'
	}, {
		name : 'sickTimeHours',
		type : 'float'
	}, {
		name : 'actualWorkHours',
		type : 'float'
	}, {
		name : 'tk1Value',
		type : 'string'
	}, {
		name : 'tk2Value',
		type : 'string'
	}, {
		name : 'tk3Value',
		type : 'string'
	}, {
		name : 'tk4Value',
		type : 'string'
	}, {
		name : 'tk5Value',
		type : 'string'
	}, {
		name : 'tk6Value',
		type : 'string'
	}, {
		name : 'tk7Value',
		type : 'string'
	}, {
		name : 'tk8Value',
		type : 'string'
	}, {
		name : 'tk9Value',
		type : 'string'
	}, {
		name : 'tk10Value',
		type : 'string'
	}, {
		name : 'clientProductionJobNumberId',
		type : 'int'
	}, {
		name : 'productionJobNumber',
		type : 'string'
	}, {
		name : 'workZoneId',
		type : 'int'
	}, {
		name : 'workZone',
		type : 'string'
	}, {
		name : 'isProduction',
		type : 'int'
	}, {
		name : 'voucherNumber',
		type : 'string'
	}, {
		name : 'workStatusId',
		type : 'int'
	}, {
		name : 'workStatus',
		type : 'string'
	}, {
		name : 'day',
		type : 'int'
	}, {
		name : 'isMultiple',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isUsage',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isVacation',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isHoliday',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isMisc',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isExpense',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isTaxable',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isCompable',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isFringeable',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isCommissionable',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isFeesable',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isSupplementalPay',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'isExpSepCheck',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'revMask',
		type : 'string'
	}, {
		name : 'expMask',
		type : 'string'
	}, {
		name : 'paysheetId',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'string'
	}, {
		name : 'expenseLocation',
		type : 'string'
	}, {
		name : 'isCwftExempt',
		type : 'int'
	} ]

});