/**
 * Security - User Model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.security.User', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idProject'
			},
			{
				name : 'flag'
			},
			{
				name : 'isSupervisorFlag'
			},
			{
				name : 'supervisorUserKey'
			},
			{
				name : 'userId'
			},
			{
				name : 'lastName'
			},
			{
				name : 'firstName'
			},
			{
				name : 'email'
			},
			{
				name : 'client'
			},
			{
				name : 'project'
			},
			{
				name : 'idOffice'
			},
			{
				name : 'idClient'
			},
			{
				name : 'isActive'
			},
			{
				name : 'isClientCoordinator'
			},
			{
				name : 'isEnforePasswordExpiry'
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
				name : 'updateCount'
			}, {
				name : 'updateUser'
			} ]
});