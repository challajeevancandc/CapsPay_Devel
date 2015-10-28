/**
 * project - Note model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.Note', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'parentTable'
	}, {
		name : 'parentKey'
	}, {
		name : 'updateCount'
	}, {
		name : 'note'
	}, {
		name : 'showOnInvoice'
	}, {
		name : 'createdDatetime'
	}, {
		name : 'addedBy'
	} ]

});