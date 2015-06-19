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
	          'CapsPay.view.system.hirelocation.HireLocationForm'//,
	          //'CapsPay.view.system.hirelocation.HireLocationGrid'
	          ],
	controller:'hirelocationviewctrl',
	viewModel:{
		type:'hirelocationviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'customgrid',
	formObjXtype:'hirelocationform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'customgrid',
        	region:'center',
        	columns:[
        	         {xtype: 'rownumberer',minWidth:40},
        	         {text:'IdUnionJurisdiction',dataIndex:'id',minWidth:200,flex:1,hidden:true},
        	         {text:'UpdateCount',dataIndex:'updateCount',minWidth:100,flex:1,hidden:true},
        	         {text:'Code',dataIndex:'hireLocationCode',minWidth:300,flex:1},
        	         {text:'Name',dataIndex:'hireLocationName',minWidth:500,flex:1}
        	         ],
        	bind:{
        		store:'{systemHireLocations}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		itemclick:'onHireLocationSelect'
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