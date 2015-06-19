/**
 * Setup-contract work location detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractworklocations.ContractWorkLocationDetail',{
	extend:'Ext.container.Container',
	xtype:'setup-contractworklocationsdetail',
	title:'Contract Work Locations',
	requires:[
	          'Ext.container.Container',
	          'Ext.grid.filters.Filters',
	          'CapsPay.view.setup.contractworklocations.ContractWorkLocationDetailController',
	          'CapsPay.view.setup.contractworklocations.ContractWorkLocationDetailModel',
	          'CapsPay.view.setup.contractworklocations.ContractWorkLocationForm',
	          'CapsPay.view.common.CustomComboGrid'
	          ],
	controller:'setupcontractworklocationsdetailctrl',
	viewModel:{
		type:'setupcontractworklocationsdetailviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'grid',
	formObjXtype:'setupcontractworklocationform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	}
	,
 items:[
        {	region:'center',
        	xtype:'grid',
//        	title:'Contract Work Locations',
        	/*comboText:'Contract Name',
        	comboStoreName:'{contractList}',
        	comboEmptyText:'Select Contract...',
        	valueField:'id',
        	gridMode:'server',
        	displayField:'contractName',*/
        	
        	tbar:[{
        		xtype:'combo',
        		fieldLabel:'Contract Name',
        		valueField:'id',
        		displayField:'contractName',
        		emptyText:'Select Contract...',
        		reference:'gridComboItemId',
        		width:'50%',
        		listConfig : {
    				minWidth : 300
    			},
        		bind:{
        			store:'{contractList}'
        		},
        		listeners:{
        			select:'onContractSelect'
        		}
        		
        	}],
        	
       	    columns: [
       	           {xtype: 'rownumberer',width:40},
       	           {
                       text     : 'Loc Code',
                       width:100,
                       dataIndex: 'locCode'
                   },  
       	           	 {
                         text     : 'Loc Name',
                         flex     : 1,
                         dataIndex: 'locName'
                     },
                     
                     {
                         text     : 'IdUnionJurisdiction',
                         width:100,
                         dataIndex: 'id',
                         hidden:true
                     },
                     {
                         text     : 'IdContractLocation',
                         width:100,
                         dataIndex: 'idContract',
                         hidden:true
                     },
                     {
                         text     : 'Update Count',
                         width:130,
                         hidden:true,
                         dataIndex: 'updateCount'
                     }
                     ],
        	bind:{
        		store:'{setupContractWorkLocationsList}'
        	},
        	flex:1
        	,
        	listeners:{
        		itemclick:'onContractWorkLocationSelect'
        	}
        	},
        {
			xtype:'setupcontractworklocationform',
			region:'south',
			url:'contractWorkLocationController/saveOrUpdateContractWorkLocation',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			isCopyBtn:false,
			reference:'setupcontractworklocationform'
		}
       
       ]
});