/**
 * Admin's setup - Over Head Type model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.OverHeadType', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'overheadType'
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