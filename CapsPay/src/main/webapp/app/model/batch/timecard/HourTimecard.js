/**
 * HourTimecard model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.batch.timecard.HourTimecard', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'workStartDate',
		type : 'string'
	}, {
		name : 'workEndDate'  ,
		type : 'string'
	}, {
		name : 'workLocation' ,
		type : 'string'
	}, {
		name : 'locationId',
		type : 'int'
	}, {
		name : 'isSickTimeAccrual',
		type : 'int'
	}, {
		name : 'timecardHeaderId',
		type : 'int'
	}, {
		name : 'contractId',
		type : 'int'
	}, {
		name : 'contractUnionId',
		type : 'int'
	}, {
		name : 'contractUnionScheduleId',
		type : 'int'
	}, {
		name : 'contractUnionScheduleOccupationId',
		type : 'int'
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
		name : 'payUnits',
		type : 'float'
	}, {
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
		name : 'tk1',
		type : 'string'
	}, {
		name : 'tk2',
		type : 'string'
	}, {
		name : 'tk3',
		type : 'string'
	}, {
		name : 'tk4',
		type : 'string'
	}, {
		name : 'tk5',
		type : 'string'
	}, {
		name : 'tk6',
		type : 'string'
	}, {
		name : 'tk7',
		type : 'string'
	}, {
		name : 'tk8',
		type : 'string'
	}, {
		name : 'tk9',
		type : 'string'
	}, {
		name : 'tk10',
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
		name : 'isProduction',
		type : 'int'
	}, {
		name : 'voucherNumber',
		type : 'string'
	}, {
		name : 'workStatusId',
		type : 'int'
	}, {
		name : 'day',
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
	}
	]

});