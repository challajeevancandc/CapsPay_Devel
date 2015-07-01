/**
 * setup client billing pool model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ClientBillingPool', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'idClientBillingPool'
	}, {
		name : 'poolName'
	}, {
		name : 'description'
	}, {
		name : 'isActive'
	}, {
		name : 'idEor'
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