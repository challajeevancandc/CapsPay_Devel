/**
 * Security - Departments Model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.security.Department', {
	extend : 'Ext.data.Model',
	idProperty : 'securityDepartmentId',
	fields : [{
		name : 'securityDepartmentId',
		type : 'int'
	}, {
		name : 'securityUserId',
		type : 'int'
	}, {
		name : 'securityUserName',
		type : 'string'
	}, {
		name : 'departmentName',
		type : 'string'
	}, {
		name : 'supervisorUserId',
		type : 'int'
	}, {
		name : 'supervisorUserName',
		type : 'string'
	}, {
		name : 'titleId',
		type : 'int'
	}, {
		name : 'titleName',
		type : 'string'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}]
});