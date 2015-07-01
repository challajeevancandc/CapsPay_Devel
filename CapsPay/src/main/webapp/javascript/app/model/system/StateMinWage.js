/**
 * This is State Minimum Wage model
 * @author svangara
 */

Ext.define('CapsPay.model.system.StateMinWage',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'IdstateMinWage'},
	        {name:'StateCode'},
	        {name:'LocCode'},
	        {name:'Idlocation'},
	        {name:'UpdateCount'},
	        {name:'MinWage'},
	        {name:'EffectiveDate'},
	        {
	    		name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        }
	        ]
});