/**
 * This is Work Zone model
 * @author svangara
 */

Ext.define('CapsPay.model.system.WorkZone',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'idworkZone'},
	        {name:'workZoneDesc'},
	        {name:'workZone'},
	        {name:'workZoneOrder'},
	        {name:'contractType'},
	        {name:'idunionlocal'},
	        
	        {name:'updateCount'},
	        {name:'updateUser'},
	        {name:'deleted'},
	        {
	    		name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        }

	        ]
});