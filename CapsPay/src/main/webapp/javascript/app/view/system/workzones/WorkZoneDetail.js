/**
* system's Work Zone details
* @author svangara
*/

Ext.define('CapsPay.view.system.workzones.WorkZoneDetail',{
	extend:'Ext.container.Container',
	xtype:'system-workzonedetail',
	title:'Work Zones by Contract Type',
	
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.workzones.WorkZoneDetailModel',
	          'CapsPay.view.system.workzones.WorkZoneDetailController',
	          'CapsPay.view.system.workzones.WorkZoneForm',
	          'CapsPay.view.system.workzones.WorkZoneGrid'
	          ],
	controller:'workzoneviewctrl',
	viewModel:{
		type:'workzoneviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'workzonegrid',
	formObjXtype:'workzoneform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'workzonegrid',
        	
        	region:'center',
        	bind:{
        		store:'{systemWorkZone}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onWorkZoneSelect'
        	}
        	},
        {
			xtype:'workzoneform',
			url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'workzoneform'
		}
       
       ]
});