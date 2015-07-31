/**
 * Batch - Note model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.batch.Note', {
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