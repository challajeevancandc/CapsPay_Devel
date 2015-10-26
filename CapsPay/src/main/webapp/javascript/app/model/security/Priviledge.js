/**
 * Security - Priviledge Model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.security.Priviledge', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'securableRoleId',
		type : 'int'
	}, {
		name : 'securityRoleId',
		type : 'int'
	}, {
		name : 'securableId',
		type : 'int'
	}, {
		name : 'securableName',
		type : 'string'
	}, {
		name : 'description',
		type : 'string'
	}, {
		name : 'updateCount',
		type : 'int'
	} ]
});