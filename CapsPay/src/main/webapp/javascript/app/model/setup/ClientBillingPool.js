/**
 * setup client billing pool model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ClientBillingPool', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'idClientBillingPool'
	}, {
		name : 'poolName'
	}, {
		name : 'description'
	}, {
		name : 'isActive'
	}, {
		name : 'idEor'
	}, {
		name : 'updateDateTime'
	}, {
		name : 'updateUser'
	}, {
		name : 'updateCount'
	}, {
		name : 'deleted'
	} ]

});