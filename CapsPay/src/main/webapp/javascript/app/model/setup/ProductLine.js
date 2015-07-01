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
	}, {
		name : 'updateUser'
	}, {
		name : 'updateCount'
	}, {
		name : 'deleted'
	}, {
		name:'updateDatetime',
    	type: 'date', convert:function(v,record){
    		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
           }
    } ]

});