/**
 * This is WcType model
 * @author svangara
 */

Ext.define('CapsPay.model.system.WcType',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'idaxWorkCompDef'},
	        {name:'workCompType'},
	        {name:'description'},
	        {name:'contractType'},
	        
	        {name:'updateCount'},
	        {name:'updateUser'},
	        {name:'deleted'}

	        ]
});