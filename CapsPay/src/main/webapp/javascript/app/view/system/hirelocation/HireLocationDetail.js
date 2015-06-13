/**
 * Hire location detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.system.hirelocation.HireLocationDetail',{
	extend:'Ext.container.Container',
	xtype:'system-hirelocationdetail',
	title:'Hire Locations',
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.hirelocation.HireLocationDetailModel',
	          'CapsPay.view.system.hirelocation.HireLocationDetailController',
	          'CapsPay.view.system.hirelocation.HireLocationForm',
	          'CapsPay.view.system.hirelocation.HireLocationGrid'
	          ],
	controller:'hirelocationviewctrl',
	viewModel:{
		type:'hirelocationviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'hirelocationgrid',
	formObjXtype:'hirelocationform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'hirelocationgrid',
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
			xtype:'hirelocationform',
			url:'hireLocationController/saveOrUpdateHireLocation',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'hirelocationform'
		}
       
       ]
});