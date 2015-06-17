/**
 * This is location grid view
 * @author kshahu
 */

Ext.define('CapsPay.view.system.location.LocationGrid',{
	extend:'Ext.grid.Panel',
	xtype:'locationgrid',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'Id',dataIndex:'idlocation',width:50,flex:1,hidden:true},
	         {text:'UpdateCount',dataIndex:'updateCount',width:100,flex:1,hidden:true},
	         {text:'Loc Code',dataIndex:'locCode',width:250,flex:1},
	         {text:'Loc Name',dataIndex:'locName',width:500,flex:1},
	         {text:'Loc State',dataIndex:'locState',width:200,flex:1},
	         {text:'Loc Local Tax Code',dataIndex:'locLocalTaxCode',width:250,flex:1},
	         {text:'Address1',dataIndex:'address1',hidden:true,width:100,flex:1},
	         {text:'City',dataIndex:'city',hidden:true,width:100,flex:1},
	         {text:'State',dataIndex:'state',hidden:true,width:100,flex:1},
	         {text:'Zip',dataIndex:'zip',hidden:true,width:100,flex:1},
	         {text:'Country',dataIndex:'country',hidden:true,width:100,flex:1},
	         {text:'Geocode',dataIndex:'geocode',hidden:true,width:100,flex:1},
	         {text:'Municipality Code',dataIndex:'municipalityCode',hidden:true,width:100,flex:1},
	         {text:'School District Code',dataIndex:'schoolDistrictCode',hidden:true,width:100,flex:1},
	         {text:'Transit District Code',dataIndex:'transitDistrictCode',hidden:true,width:100,flex:1},
	         {text:'IsHideOnExternal',dataIndex:'isHideOnExternal',hidden:true,width:100,flex:1},
	         {text:'Update User',dataIndex:'updateUser',hidden:true,width:100,flex:1},
	         {text:'Update DateTime',dataIndex:'updateDatetime',flex:1,hidden:true,width:100,flex:1}
	         
	         ]
});