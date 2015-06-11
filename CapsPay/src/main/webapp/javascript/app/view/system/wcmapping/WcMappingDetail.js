/**
* system's W/c Mapping details
* @author svangara
*/

Ext.define('CapsPay.view.system.wcmapping.WcMappingDetail',{
	extend:'Ext.container.Container',
	xtype:'system-wcmappingdetail',
	title:'Workers Comp Mapping',
	
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.wcmapping.WcMappingDetailModel',
	          'CapsPay.view.system.wcmapping.WcMappingDetailController',
	          'CapsPay.view.system.wcmapping.WcMappingForm',
	          'CapsPay.view.system.wcmapping.WcMappingGrid'
	          ],
	controller:'wcmappingviewctrl',
	viewModel:{
		type:'wcmappingviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'wcmappinggrid',
	formObjXtype:'wcmappingform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'wcmappinggrid',
        	
        	region:'center',
        	bind:{
        		store:'{systemWcMapping}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onWcMappingSelect'
        	}
        	},
        {
			xtype:'wcmappingform',
			url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'wcmappingform'
		}
       
       ]
});