/**
 * Admin's setup - W/C Code model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.WcCode', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'wcCode'
	}, {
		name : 'description'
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