/**
 * Security - Priviledge Model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.security.Priviledge', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'idSecurityRole'
	}, {
		name : 'idSecuritySecurable'
	}, {
		name : 'secureableName'
	}, {
		name : 'description'
	}, {
		name : 'updateCount'
	} ]
});