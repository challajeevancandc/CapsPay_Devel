/**
 * setup - product line model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ProductLine', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'productLine'
	}, {
		name : 'description'
	}, {
		name : 'status'
	}, {
		name : 'acctMask'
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