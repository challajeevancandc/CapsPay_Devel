/**
 * This is WcType model
 * @author svangara
 */

Ext.define('CapsPay.model.system.WcType',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'workCompType'},
	        {name:'description'},
	        {name:'contractType', type:'string'},
	        
	        {name:'updateDateTime'},
	        {name:'updateCount'},
	        {name:'deleted', type:'int'},
	        {name:'updateUser'}

	        ]
});