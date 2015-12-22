/**
 * Timecard - PayType model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.batch.timecard.PayType', {
	extend : 'Ext.data.Model',
	idProperty : 'payTypeId',
	fields : [ {
		name : 'payTypeId',
		type : 'int'
	}, {
		name : 'payType'  ,
		type : 'string'
	}, {
		name : 'description' ,
		type : 'string'
	}]
});