/**
 * Timecard - Deduction model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.batch.timecard.Deduction', {
	extend : 'Ext.data.Model',
	idProperty : 'timecardDeductionId',
	fields : [ {
		name : 'timecardDeductionId',
		type : 'int'
	}, {
		name : 'timecardHeaderId'  ,
		type : 'int'
	}, {
		name : 'deductionTypeId' ,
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
		name : 'description',
		type : 'string'
	}, {
		name : 'calculatedOn',
		type : 'string'
	}, {
		name : 'calculatedBy',
		type : 'string'
	}, {
		name : 'calculatedRate',
		type : 'string'
	}, {
		name : 'calculateOn',
		type : 'string'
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
		name : 'isNotTaken',
		type : 'int'
	}, {
		name : 'preTax',
		type : 'string'
	}, {
		name : 'priority',
		type : 'int'
	}, {
		name : 'bankAccount',
		type : 'string'
	}, {
		name : 'bankRoute',
		type : 'string'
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
		name : 'clientProdJobNumberId',
		type : 'string'
	}, {
		name : 'batchType',
		type : 'string'
	}
	]

});