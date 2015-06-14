/**
 * Office detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.offices.OfficeDetail',{
	extend:'Ext.container.Container',
	xtype:'setup-officedetail',
	title:'Offices',
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.setup.offices.OfficeDetailModel',
	          'CapsPay.view.setup.offices.OfficeDetailController',
	          'CapsPay.view.setup.offices.OfficeForm',
	          'CapsPay.view.setup.offices.OfficeGrid'
	          ],
	controller:'setupofficeviewctrl',
	viewModel:{
		type:'setupofficeviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'officegrid',
	formObjXtype:'officeform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'officegrid',
        	region:'center',
        	bind:{
        		store:'{setupOffices}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onOfficeSelect'
        	}
        	},
        {
			xtype:'officeform',
			url:'officeController/saveOrUpdateOffice',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'officeform'
		}
       
       ]
});