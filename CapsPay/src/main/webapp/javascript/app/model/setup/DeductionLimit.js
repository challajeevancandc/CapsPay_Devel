/**
 * Admin's setup - Deduction Limit model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.DeductionLimit', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'symmetryTaxId'
	}, {
		name : 'class'
	}, {
		name : 'year'
	}, {
		name : 'ytdLimit'
	}, {
		name : 'minAgeForCatchUp'
	}, {
		name : 'catchUpLimit'
	}, {
		name : 'updateUser'
	}, {
		name : 'updateCount'
	}, {
		name : 'deleted'
	}, {name:'updateDatetime',
    	type: 'date', convert:function(v,record){
    		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
           }
    } ]

});