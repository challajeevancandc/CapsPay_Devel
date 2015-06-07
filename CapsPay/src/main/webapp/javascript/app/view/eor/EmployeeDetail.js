Ext.define('CapsPay.view.eor.EmployeeDetail',{
	extend:'Ext.container.Container',
	xtype:'employeedetail',
	title:'EOR Maintenance',
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.eor.EmployeeDetailModel',
	          'CapsPay.view.eor.EmployeeDetailController',
	          'CapsPay.view.eor.Employee',
	          'CapsPay.view.eor.EmployeeGrid'
	          ],
	controller:'employeeviewctrl',
	viewModel:{
		type:'employeeviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'employeegrid',
	formObjXtype:'employeeform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'employeegrid',
        	region:'center',
        	bind:{
        		store:'{EorEmployees}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onEmployeeSelect'
        	}
        	},
        {
			xtype:'employeeform',
			url:CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'employeeform'
		}
       
       ]
});