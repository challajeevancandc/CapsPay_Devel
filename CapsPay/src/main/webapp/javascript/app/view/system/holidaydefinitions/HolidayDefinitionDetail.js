/**
* system's HolidayDefinition details
* @author svangara
*/

Ext.define('CapsPay.view.system.holidaydefinitions.HolidayDefinitionDetail',{
	extend:'Ext.container.Container',
	xtype:'system-holidaydefinitiondetail',
	title:'Holiday Definitions',
	
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.holidaydefinitions.HolidayDefinitionDetailModel',
	          'CapsPay.view.system.holidaydefinitions.HolidayDefinitionDetailController',
	          'CapsPay.view.system.holidaydefinitions.HolidayDefinitionForm',
	          'CapsPay.view.system.holidaydefinitions.HolidayDefinitionGrid'
	          ],
	controller:'holidaydefinitionviewctrl',
	viewModel:{
		type:'holidaydefinitionviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'holidaydefinitiongrid',
	formObjXtype:'holidaydefinitionform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'holidaydefinitiongrid',
        	region:'center',
        	bind:{
        		store:'{systemHolidayDefinition}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onHolidayDefinitionSelect'
        	}
        	},
        {
			xtype:'holidaydefinitionform',
			url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'holidaydefinitionform'
		}
       
       ]
});