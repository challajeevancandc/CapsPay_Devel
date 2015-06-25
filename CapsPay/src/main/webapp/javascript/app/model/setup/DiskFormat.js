/**
 * Admin's setup - disk format model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.DiskFormat', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'diskFormat'
	}, {
		name : 'amCustomerNumber'
	},{
		name : 'updateDateTime'
	}, {
		name : 'updateUser'
	}, {
		name : 'updateCount'
	}, {
		name : 'deleted'
	} ]

});