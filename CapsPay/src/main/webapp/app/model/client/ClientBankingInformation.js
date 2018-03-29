/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.client.ClientBankingInformation', {
	extend : 'Ext.data.Model',
	idProperty : 'clientBankingInformationId',
	fields : [{
		name : 'clientBankingInformationId',
		type : 'int'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'isActive',
		type : 'int'
	}, {
		name : 'bankName',
		type : 'string'
	}, {
		name : 'bankRoute',
		type : 'string'
	}, {
		name : 'accountType',
		type : 'string'
	}, {
		name : 'bankAccount',
		type : 'string'
	}, {
		name : 'limitAmount',
		type : 'float'
	}, {
		name : 'preNoteStatus',
		type : 'string'
	}, {
		name : 'preNoteStatusDate',
		type : 'string'
	}, {
		name : 'sequence',
		type : 'int'
	}, {
		name : 'comments',
		type : 'string'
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
		name : 'restrictBankProjectId',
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
	}]
});