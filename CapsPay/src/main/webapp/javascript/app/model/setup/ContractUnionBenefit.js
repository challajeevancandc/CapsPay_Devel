/**
 * setup contract union benefit group model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnionBenefit', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'effectiveDate'
	}, {
		name : 'unionId'
	}, {
		name : 'description'
	}, {
		name : 'benefitGroup'
	}, {
		name : 'unionCode'
	}, {
		name : 'rateGroup'
	}, {
		name : 'productionCode'
	}, {
		name : 'updateCount'
	}, {
		name : 'updateUser'
	}, {
		name : 'deleted'
	}, {
		name:'updateDatetime',
    	type: 'date', convert:function(v,record){
    		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
           }
    }, ]

});