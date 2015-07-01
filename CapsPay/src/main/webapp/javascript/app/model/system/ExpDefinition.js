/**
 * This is ExpDefinition model
 * @author svangara
 */

Ext.define('CapsPay.model.system.ExpDefinition',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'IdexpenseDefinition'},
	        {name:'UpdateCount'},
	        {name:'ExpenseCode'},
	        {name:'ExpenseName'},
	        {name:'ExpenseDescription'},
	        {name:'AmPayCode'},
	        {name:'Taxable'},
	        {name:'Fringeable'},
	        {name:'ScaleRate'},
	        
	        {name:'idcontract'},
	        {name:'contractName'},
	        {name:'ContractScaleRate'},
	        {
	    		name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        }
	        ]
});