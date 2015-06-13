/**
 * Clients model
 * @author kshahu
 */

Ext.define('CapsPay.model.client.Clients',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'clientName'},
	        {name:'ClientType'},
	        {name:'AmDept'},
	        {name:'UserIdPrefix'},
	        {name:'TimeCardSOW'},
	        {name:'IsActive'},
	        {name:'ProjectCount'},
	        {name:'IsSendCheckToClient'}
	        ]
	
});