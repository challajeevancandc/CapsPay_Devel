/**
 * This is location grid view
 * @author kshahu
 */

Ext.define('CapsPay.view.system.location.LocationGrid',{
	extend:'Ext.grid.Panel',
	xtype:'locationgrid',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'IdLocation',dataIndex:'IdLocation',hidden:true},
	         {text:'UpdateCount',dataIndex:'UpdateCount',hidden:true},
	         {text:'Loc Code',dataIndex:'LocCode'},
	         {text:'Loc Name',dataIndex:'LocName',flex:1},
	         {text:'Loc State',dataIndex:'LocState'},
	         {text:'Loc Local Tax Code',dataIndex:'LocLocalTaxCode'},
	         {text:'Address1',dataIndex:'Address1',hidden:true},
	         {text:'City',dataIndex:'City',hidden:true},
	         {text:'State',dataIndex:'State',hidden:true},
	         {text:'Zip',dataIndex:'Zip',hidden:true},
	         {text:'Country',dataIndex:'Country',hidden:true},
	         {text:'Geocode',dataIndex:'Geocode',hidden:true},
	         {text:'Municipality Code',dataIndex:'MunicipalityCode',hidden:true},
	         {text:'School District Code',dataIndex:'SchoolDistrictCode',hidden:true},
	         {text:'Transit District Code',dataIndex:'TransitDistrictCode',hidden:true},
	         {text:'IsHideOnExternal',dataIndex:'IsHideOnExternal',hidden:true},
	         {text:'Update User',dataIndex:'UpdateUser',hidden:true},
	         {text:'Update DateTime',dataIndex:'UpdateDateTime',flex:1,hidden:true}
	         
	         ]
});