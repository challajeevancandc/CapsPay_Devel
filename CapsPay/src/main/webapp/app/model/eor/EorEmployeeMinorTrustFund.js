/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.EorEmployeeMinorTrustFund', {
	extend : 'Ext.data.Model',
	idProperty : 'eorEmployeeMinorTrustFundId',
	fields : [{
		name : 'eorEmployeeMinorTrustFundId',
		type : 'int'
	}, {
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'vendorId',
		type : 'int'
	}, {
		name : 'vendor2Id',
		type : 'int'
	}, {
		name : 'state',
		type : 'string'
	}, {
		name : 'effectiveDate',
		type : 'string'
	}, {
		name : 'expiryDate',
		type : 'string'
	}, {
		name : 'accountNumber',
		type : 'string'
	}, {
		name : 'withholdPercent',
		type : 'float'
	}, {
		name : 'minimumContract',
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
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'createDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.createDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'vendorNumber',
		type : 'string'
	}, {
		name : 'vendorName',
		type : 'string'
	}, {
		name : 'vendorAddress',
		type : 'string'
	}, {
		name : 'vendorCity',
		type : 'string'
	}, {
		name : 'vendorState',
		type : 'string'
	}, {
		name : 'vendorZip',
		type : 'string'
	}, {
		name : 'vendorCountry',
		type : 'string'
	}, {
		name : 'vendor2Number',
		type : 'string'
	}, {
		name : 'vendor2Name',
		type : 'string'
	}, {
		name : 'vendor2Address',
		type : 'string'
	}, {
		name : 'vendor2City',
		type : 'string'
	}, {
		name : 'vendor2State',
		type : 'string'
	}, {
		name : 'vendor2Zip',
		type : 'string'
	}, {
		name : 'vendor2Country',
		type : 'string'
	}, {
		name : 'outStandingCredit',
		type : 'string'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'bankName',
		type : 'string'
	}, {
		name : 'bankRoute',
		type : 'string'
	}, {
		name : 'bankAccount',
		type : 'string'
	}, {
		name : 'preferredPaymentMethod',
		type : 'string'
	}, {
		name : 'bankAddress',
		type : 'string'
	}, {
		name : 'bankCity',
		type : 'string'
	}, {
		name : 'bankState',
		type : 'string'
	}, {
		name : 'zip',
		type : 'string'
	}]
});