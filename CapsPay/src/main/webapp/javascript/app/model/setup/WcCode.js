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