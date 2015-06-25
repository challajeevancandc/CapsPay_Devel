/**
 * setup - cost group model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.CostGroup', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'costGroup'
	}, {
		name : 'description'
	}, {
		name : 'acctType'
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