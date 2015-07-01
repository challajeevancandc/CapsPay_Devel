/**
 * setup contract-union-deduction model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnionDeduction', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'priority'
	}, {
		name : 'description'
	}, {
		name : 'effectiveDate'
	}, {
		name : 'deductionType'
	}, {
		name : 'rate'
	}, {
		name : 'ytdLimit'
	}, {
		name : 'active'
	}, {
		name : 'deleted'
	}, {
		name:'updateDatetime',
    	type: 'date', convert:function(v,record){
    		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
           }
    } ]

});