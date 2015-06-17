/**
 * System's loaction model
 * @author kshahu
 */

Ext.define('CapsPay.model.system.Location',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'locCode'},
	        {name:'locName'},
	        {name:'locState'},
	        {name:'locLocalTaxCode'},
	        {name:'address1'},
	        {name:'city'},
	        {name:'state'},
	        {name:'zip'},
	        {name:'country'},
	        {name:'geocode'},
	        {name:'municipalityCode'},
	        {name:'schoolDistrictCode'},
	        {name:'transitDistrictCode'},
	        {name:'isHideOnExternal'},
	        {name:'deleted'},
	        {name:'updateCount'},
	        {name:'updateDatetime'},
	        {name:'updateUser'}
	        ]
	
});