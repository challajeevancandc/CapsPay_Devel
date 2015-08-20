/**
 * Security - User Model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.security.User', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'idOffice',
				type : 'int'
			},
			{
				name : 'idClient',
				type : 'int'
			},
			{
				name : 'client',
				type : 'string'
			},
			{
				name : 'idProject',
				type : 'int'
			},
			{
				name : 'project',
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
			{
				name : 'flag',
				type : 'int'
			},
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
				name : 'isEnforePasswordExpiry',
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
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});