/**
 * setup contracts model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.Contracts',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'locCode'},
	        {name:'locName'},
	        {name:'idLocation'},
	        {name:'idContract'},
	        {name:'updateCount'},
	        {name:'updateUser'},
	        {name:'updateDateTime'},
	        {name:'deleted'}
	        ]
	
});