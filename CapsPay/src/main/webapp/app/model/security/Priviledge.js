/**
 * Security - Priviledge Model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.security.Priviledge', {
	extend : 'Ext.data.Model',
	idProperty : 'securableId',
	fields : [ {
		name : 'securableId',
		type : 'int'
	}, {
		name : 'securableRoleId',
		type : 'int'
	}, {
		name : 'securityRoleId',
		type : 'int'
	}, {
		name : 'secureableName',
		type : 'string'
	}, {
		name : 'description',
		type : 'string'
	}, {
		name : 'updateCount',
		type : 'int'
	},
	 {
		name : 'updateUser',
		type : 'int'
	},
	 {
		name : 'deleted',
		type : 'int'
	},
	{
		name : 'isChecked',
		type : 'int'
	}
	]
});