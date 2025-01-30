/**
 * Timecard - Deduction model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.timecard.Deduction', {
	extend : 'Ext.data.Model',
	// idProperty : 'timecardDeductionId',
	fields : [{
		name : 'timecardDeductionId',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'timecardHeaderId',
		type : 'int'
	}, {
		name : 'deductionTypeId',
		type : 'int'
	}, {
		name : 'eorEmployeeDeductionId',
		type : 'int'
	}, {
		name : 'contractUnionDeductionId',
		type : 'int'
	}, {
		name : 'batchDeductionId',
		type : 'int'
	}, {
		name : 'vendorId',
		type : 'int'
	}, {
		name : 'deductionDate',
		type : 'string'
	}, {
		name : 'deductionType',
		type : 'string'
	}, {
		name : 'calculateBy',
		type : 'string'
	}, {
		name : 'calculateRate',
		type : 'float'
	}, {
		name : 'amountCalculatedOn',
		type : 'float'
	}, {
		name : 'amount',
		type : 'float'
	}, {
		name : 'note',
		type : 'string'
	}, {
		name : 'isOneTimeDeduction',
		type : 'int'
	}, {
		name : 'isBillableDeduction',
		type : 'int'
	}, {
		name : 'isZeroNetCheck',
		type : 'int'
	}, {
		name : 'isNotTaken',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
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
		name : 'batchType',
		type : 'string'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'string',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'userId',
		type : 'string'
	},{
		name : 'wireTemplateId',
		type : 'string'
	}]

});