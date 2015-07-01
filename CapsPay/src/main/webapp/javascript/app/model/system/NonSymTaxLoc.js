/**
 * System's Non-Symmetry Tax Location model
 * @author svangara
 */

Ext.define('CapsPay.model.system.NonSymTaxLoc',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'idtaxNonSymmetry'},
	        {name:'description'},
	        {name:'idlocation'},
	        {name:'locCode'},
	        {name:'locName'},
	        {name:'LocationLvl'},
	        {
	    		name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        }
	        ]
	
});