/**
 * Setup-contract hire location detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contracthirelocations.ContractHireLocationDetail',{
	extend:'Ext.container.Container',
	xtype:'setup-contracthirelocationsdetail',
	title:'Contract Hire Locations',
	requires:[
	          'Ext.container.Container',
	          'Ext.grid.filters.Filters',
	          'CapsPay.view.setup.contracthirelocations.ContractHireLocationDetailController',
	          'CapsPay.view.setup.contracthirelocations.ContractHireLocationDetailModel',
	          'CapsPay.view.setup.contracthirelocations.ContractHireLocationForm',
	          'CapsPay.view.common.CustomComboGrid'
	          ],
	controller:'setupcontracthirelocationsdetailctrl',
	viewModel:{
		type:'setupcontracthirelocationsdetailviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'customcombogrid',
	formObjXtype:'setupcontracthirelocationform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	}
	,
 items:[
        {	region:'center',
        	xtype:'customcombogrid',
        	title:'Contract Hire Locations',
        	autoScroll:true,
        	comboText:'Contract Name',
        	comboStoreName:'{contractList}',
        	comboEmptyText:'Select Contract...',
        	valueField:'id',
        	displayField:'contractName',
        	//title:'OT Rule Assignment',
        	gridMode:'remote',
       	    columns: [
       	           {xtype: 'rownumberer',width:40},
                     {
                         text     : 'Loc Name',
                         flex     : 1,
                         dataIndex: 'hireLocationName'
                     },
                     {
                         text     : 'Loc Code',
                         width:100,
                         dataIndex: 'hireLocationCode'
                     },
                     {
                         text     : 'IdUnionJurisdiction',
                         width:100,
                         dataIndex: 'id'
                     },
                     {
                         text     : 'IdContractLocation',
                         width:100,
                         dataIndex: 'idContract'
                     },
                     {
                         text     : 'Update Count',
                         width:130,
                         hidden:true,
                         dataIndex: 'updateCount'
                     }
                     ],
        	bind:{
        		store:'{setupContractHireLocationsList}'
        	},
        	flex:1
        	,
        	listeners:{
        		selectionchange:'onContractHireLocationSelect'
        	}
        	},
        {
			xtype:'setupcontracthirelocationform',
			region:'south',
			url:'',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			isCopyBtn:false,
			reference:'setupcontracthirelocationform'
		}
       
       ]
});