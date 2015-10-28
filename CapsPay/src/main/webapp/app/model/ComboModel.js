Ext.define('CapsPay.model.ComboModel',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'name'},
	        {name:'id'},
	        {name:'value'},
	        {name:'description'}
	        ]
/*,
	        proxy: {
	            type: 'memory',
	            reader: {
	                type: 'json'//,
	               // rootProperty: 'employees'
	            }
	        }*/
	
});