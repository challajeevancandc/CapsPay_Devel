Ext.define('CapsPay.model.ClientsModel',{
	extend:'Ext.data.Model',
	fields:[
	        /*ot rules model  for grid store*/
	        {name:'clientName'},
	        {name:'ClientType'},
	        {name:'AmDept'},
	        {name:'UserIdPrefix'},
	        {name:'TimeCardSOW'},
	        {name:'IsActive'},
	        {name:'ProjectCount'},
	        {name:'IsSendCheckToClient'}
	        /*eo ot rules model*/
	        
	        
	        ]
/*,
	        proxy: {
	            type: 'memory',
	            reader: {
	                type: 'json',
	                rootProperty: 'employees'
	            }
	        }*/
	
});