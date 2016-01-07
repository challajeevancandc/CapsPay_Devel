/**
 * Batch - Note model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.batch.Note', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'textId',
		type : 'int'
	}, {
		name : 'parentTable',
		type : 'string'
	}, {
		name : 'parentKey',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'note',
		type : 'string'
	}, {
		name : 'isShowOnInvoice',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}]

});