/**
 * Admin's setup - Category Type model
 * @author svangara
 */

Ext.define('CapsPay.model.setup.CategoryType', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'ideor'
	}, {
		name:'catType',
	}, {
		name : 'description'
	}, {
		name : 'updateDatetime'
	}, {
		name : 'updateCount'
	}, {
		name : 'updateUser'
	}, {
		name : 'deleted'
	} ]

});