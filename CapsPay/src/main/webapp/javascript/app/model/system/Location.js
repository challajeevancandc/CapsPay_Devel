/**
 * System's loaction model
 * @author kshahu
 */

Ext.define('CapsPay.model.system.Location',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'IdLocation'},
	        {name:'UpdateCount'},
	        {name:'LocCode'},
	        {name:'LocName'},
	        {name:'LocState'},
	        {name:'LocLocalTaxCode'},
	        {name:'Address1'},
	        {name:'City'},
	        {name:'State'},
	        {name:'Zip'},
	        {name:'Country'},
	        {name:'Geocode'},
	        {name:'MunicipalityCode'},
	        {name:'SchoolDistrictCode'},
	        {name:'TransitDistrictCode'},
	        {name:'IsHideOnExternal'},
	        {name:'UpdateUser'},
	        {name:'UpdateDateTime'}
	        ]
	
});