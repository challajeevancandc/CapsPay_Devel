/**
 * setup - cost group model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.CostGroup', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'costGroup'
	}, {
		name : 'description'
	}, {
		name : 'acctType'
	},{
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