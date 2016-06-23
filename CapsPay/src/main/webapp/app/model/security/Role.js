/**
 * Security - Role Model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.security.Role', {
	extend : 'Ext.data.Model',
	idProperty : 'securityRoleId',
	fields : [
			{
				name : 'securityRoleId',
				type : 'int'
			},
			{
				name : 'securityUserId',
				type : 'int'
			},
			{
				name : 'securityUserRoleId',
				type : 'int'
			},
			{
				name : 'roleName',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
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
			} ]
});