/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.EorEmployeeCorporation', {
	extend : 'Ext.data.Model',
	idProperty : 'eorEmployeeCorporationId',
	fields : [{
		name : 'eorEmployeeCorporationId',
		type : 'int'
	}, {
		name : 'eorId',
		type : 'int'
	}, {
		name : 'corpName',
		type : 'string'
	}, {
		name : 'fedId',
		type : 'string'
	}, {
		name : 'address1',
		type : 'string'
	}, {
		name : 'address2',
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
		name : 'phone1',
		type : 'string'
	}, {
		name : 'phone2',
		type : 'string'
	}, {
		name : 'country',
		type : 'string'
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
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'isSameAsPermanentAddress',
		type : 'int'
	}, {
		name : 'isSameAsMailingAddress',
		type : 'int'
	}, {
		name : 'isW9Received',
		type : 'int'
	}, {
		name : 'lastW9VerifiedDate',
		type : 'string'
	}, {
		name : 'corpType',
		type : 'string'
	}, {
		name : 'isLOIReceived',
		type : 'int'
	}, {
		name : 'isLOIReceivedDate',
		type : 'string'
	}, {
		name : 'isLOIExpiryDate',
		type : 'string'
	}, {
		name : 'loiUserId',
		type : 'string'
	}, {
		name : 'loiUpdateDatetime',
		type : 'string'
	}, {
		name : 'loiUpdatedBy',
		type : 'int'
	} /*{
		name : 'loanOutSubmittedDate',
		type : 'string'
	}*/]
});