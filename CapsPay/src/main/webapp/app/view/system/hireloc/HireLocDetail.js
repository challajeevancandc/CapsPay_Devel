/**
 * Hire location detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.system.hireloc.HireLocDetail',{
	extend:'Ext.container.Container',
	xtype:'system-hirelocationdetail',
	title:'Hire Locations',
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.hireloc.HireLocDetailModel',
	          'CapsPay.view.system.hireloc.HireLocDetailController',
	          'CapsPay.view.system.hireloc.HireLocForm',
	          'CapsPay.view.system.hireloc.HireLocGrid'
	          ],
	controller:'hirelocationviewctrl',
	viewModel:{
		type:'hirelocationviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'hirelocgrid',
	formObjXtype:'hirelocform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'hirelocgrid',
        	region:'center',
        	bind:{
        		store:'{systemHireLocations}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onHireLocationSelect'
        	}
        	},
        {
			xtype:'hirelocform',
			url:CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'hirelocform'
		}
       
       ]
});