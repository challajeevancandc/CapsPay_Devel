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
	gridReference : 'contractHireLocationGrid',
	formReference : 'contractHireLocationForm',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	}
	,
 items:[
        {	region:'center',
        	xtype:'customgrid',
        	reference : 'contractHireLocationGrid',
        	titleText:'Contract Hire Locations',
        	autoScroll:true,
        	tbar : [ {
    			xtype : 'combo',
    			fieldLabel : 'Contract Name',
    			valueField : 'id',
    			displayField : 'contractName',
    			emptyText : 'Select Contract...',
    			reference : 'gridContractHireLocationCmb',
    			queryMode:'local',
    			width : '50%',
    			listConfig : {
    				minWidth : 300
    			},
    			bind : {
    				store : '{contractList}'
    			},
    			listeners : {
    				select : 'onContractSelect'
    			}

    		} ],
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
			reference:'contractHireLocationForm'
		}
       
       ]
});