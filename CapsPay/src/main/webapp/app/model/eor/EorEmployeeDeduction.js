/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.EorEmployeeDeduction', {
	extend : 'Ext.data.Model',
	idProperty : 'eorEmployeeDeductionId',
	fields : [{
		name : 'eorEmployeeDeductionId',
		type : 'int'
	}, {
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'deductionTypeId',
		type : 'int'
	}, {
		name : 'contractUnionId',
		type : 'int'
	}, {
		name : 'unionLocalId',
		type : 'int'
	}, {
		name : 'description',
		type : 'string'
	}, {
		name : 'isBillableDeduction',
		type : 'int'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'invoiceGroupId',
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
		name : 'calculateBy',
		type : 'string'
	}, {
		name : 'calculateOn',
		type : 'string'
	}, {
		name : 'calculateRate',
		type : 'float'
	}, {
		name : 'payCycle',
		type : 'string'
	}, {
		name : 'capLifetimeAmount',
		type : 'float'
	}, {
		name : 'capYtdAmount',
		type : 'float'
	}, {
		name : 'capWorkPeriodAmount',
		type : 'float'
	}, {
		name : 'capMonthAmount',
		type : 'float'
	}, {
		name : 'capCheckAmount',
		type : 'float'
	}, {
		name : 'vendorId',
		type : 'int'
	}, {
		name : 'bankAccount',
		type : 'string'
	}, {
		name : 'bankRoute',
		type : 'string'
	}, {
		name : 'netCheckMinimum',
		type : 'float'
	}, {
		name : 'inActiveReason',
		type : 'string'
	}, {
		name : 'priority',
		type : 'int'
	}, {
		name : 'effectiveDate',
		type : 'string'
	}, {
		name : 'capYtdCatchupAmount',
		type : 'float'
	}, {
		name : 'isZeroNet',
		type : 'int'
	}, {
		name : 'employeeMatchPercent',
		type : 'float'
	}, {
		name : 'employeeMatchAmount',
		type : 'float'
	}, {
		name : 'isActive',
		type : 'int'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'createDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.createDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'clientName',
		type : 'string'
	}, {
		name : 'unionId',
		type : 'string'
	}, {
		name : 'deductionType',
		type : 'string'
	}, {
		name : 'deductionDescription',
		type : 'string'
	}, {
		name : 'vendorNumber',
		type : 'string'
	}, {
		name : 'vendorName',
		type : 'string'
	}, {
		name : 'address1',
		type : 'string'
	}, {
		name : 'city',
		type : 'string'
	}, {
		name : 'state',
		type : 'string'
	}, {
		name : 'zip',
		type : 'string'
	}, {
		name : 'country',
		type : 'string'
	}, {
		name: 'isRestrictToClientParent',
		type : 'int'
	},{
		name: 'wireTemplateId',
		type : 'string'
	},{
		name: 'isAllow401KCatchUp',
		type : 'int'
	},{
		name: 'isHighlyCompensated',
		type : 'int'
	},{
		name: 'symmetryTaxId',
		type : 'int'
	}]
});