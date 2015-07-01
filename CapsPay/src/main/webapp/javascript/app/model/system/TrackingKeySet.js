/**
 * This is TrackingKeySet model
 * @author svangara
 */

Ext.define('CapsPay.model.system.TrackingKeySet',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'setName'},
	        
	        {name:'tk1Name'},
	        {name:'tk1Allow'},
	        {name:'tk1Req'},
	        
	        {name:'tk2Name'},
	        {name:'tk2Allow'},
	        {name:'tk2Req'},
	        
	        {name:'tk3Name'},
	        {name:'tk3Allow'},
	        {name:'tk3Req'},
	        
	        {name:'tk4Name'},
	        {name:'tk4Allow'},
	        {name:'tk4Req'},
	        
	        {name:'tk5Name'},
	        {name:'tk5Allow'},
	        {name:'tk5Req'},
	        
	        {name:'tk6Name'},
	        {name:'tk6Allow'},
	        {name:'tk6Req'},
	        
	        {name:'tk7Name'},
	        {name:'tk7Allow'},
	        {name:'tk7Req'},
	        
	        {name:'tk8Name'},
	        {name:'tk8Allow'},
	        {name:'tk8Req'},
	        
	        {name:'tk9Name'},
	        {name:'tk9Allow'},
	        {name:'tk9Req'},
	        
	        {name:'tk10Name'},
	        {name:'tk10Allow'},
	        {name:'tk10Req'},
	        
	        {name:'deleted'},
	        {name:'updateCount'},
	        {name:'updateUser'},
	        {
	    		name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        }
	        ]
});