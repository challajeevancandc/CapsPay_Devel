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
	        {name:'deleted'}

	        ]
});