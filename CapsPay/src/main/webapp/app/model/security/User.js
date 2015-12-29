/**
 * Security - User Model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.security.User', {
	extend : 'Ext.data.Model',
	idProperty : 'securityUserId',
	fields : [
			{
				name : 'securityUserId',
				type : 'int'
			},
			{
				name : 'officeId',
				type : 'int'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'clientName', 
				type : 'string'
			},
			{
				name : 'projectId',
				type : 'int'
			},
			{
				name : 'projectName', 
				type : 'string'
			},
			{
				name : 'userId',
				type : 'string'
			},
			{
				name : 'lastName',
				type : 'string'
			},
			{
				name : 'firstName',
				type : 'string'
			},
			{
				name : 'email',
				type : 'string'
			},
			/*{
				name : 'flag', //
				type : 'int'
			},*/
			{
				name : 'isSupervisorFlag',
				type : 'int'
			},
			{
				name : 'isClientCoordinator',
				type : 'int'
			},
			{
				name : 'supervisorUserKey',
				type : 'int'
			},
			{
				name : 'isActive',
				type : 'int'
			},
			{
				name : 'isEnforcePasswordExpire',
				type : 'int'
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
			},
			{
				name : 'updatedUserId',
				type : 'string'
			} ]
});