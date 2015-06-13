/**
 * Setup-contracts detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contracts.ContractsDetail',{
	extend:'Ext.container.Container',
	xtype:'setup-contractsdetail',
	title:'Contracts',
	requires:[
	          'Ext.container.Container',
	          'Ext.grid.filters.Filters',
	          'CapsPay.view.setup.contracts.ContractsDetailController',
	          'CapsPay.view.setup.contracts.ContractsDetailModel',
	          'CapsPay.view.setup.contracts.ContractsForm',
	          'CapsPay.view.common.SearchGrid'
	          ],
	controller:'setupcontractsdetailctrl',
	viewModel:{
		type:'setupcontractsdetailviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'searchgrid',
	formObjXtype:'setupcontractsform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	}
	,
 items:[
        {	region:'center',
        	xtype:'searchgrid',
        	title:'Contracts',
        	//fieldname:'Rule Name',
        	//searchTextDisplay:'Search rule name...',
        	gridSearchEnabled:false,
        	plugins: 'gridfilters',
       	    columns: [
       	           {xtype: 'rownumberer',width:40},
                     {
                         text     : 'Contract Name',
                         flex     : 1,
                         dataIndex: 'contractName',
                         filter: {
                             type: 'string',
                             itemDefaults: {
                                 emptyText: 'Search for Contract Name...'
                             }
                         }
                     },
                     {
                         text     : 'Description',
                         width:100,
                         dataIndex: 'description'
                     },
                     {
                         text     : 'Contract Type',
                         width:100,
                         dataIndex: 'contractType'
                     },
                     {
                         text     : 'Day Round',
                         width:100,
                         dataIndex: 'timeRoundingDayMins'
                     },
                     {
                         text     : 'Punch Round',
                         width:100,
                         dataIndex: 'timeRoundingPunchMins'
                     },
                     {
                         text     : 'IdContract',
                         width:100,
                         hidden:true,
                         dataIndex: 'id'
                     },
                     {
                         text     : 'AM Contract Type',
                         width:130,
                         hidden:true,
                         dataIndex: 'amContractType'
                     },
                     {
                         text     : 'Update Count',
                         width:130,
                         hidden:true,
                         dataIndex: 'updateCount'
                     },
                     {
                         text     : 'Gold Time Supported',
                         width:140,
                         hidden:true,
                         dataIndex: 'goldTimeSupported'
                     },
                     {
                         text     : 'Travel Hours Min',
                         width:140,
                         hidden:true,
                         dataIndex: 'travelHoursMin'
                     },
                     {
                         text     : 'Travel Hours Max',
                         width:140,
                         hidden:true,
                         dataIndex: 'travelHoursMax'
                     },
                     {
                         text     : 'OT Rounding Mins',
                         width:140,
                         hidden:true,
                         dataIndex: 'otRoundingMins'
                     },
                     {
                         text     : 'Consec Days from Prev Week',
                         width:140,
                         hidden:true,
                         dataIndex: 'prevWkConsecDays'
                     },
                     {
                         text     : 'Sunday is Day 7',
                         width:140,
                         hidden:true,
                         dataIndex: 'sundayIsDay7'
                     },
                     {
                         text     : 'Calc Fringes',
                         width:140,
                         hidden:true,
                         dataIndex: 'calcFringes'
                     },
                     {
                         text     : 'Does Not Require Hire Locations',
                         width:200,
                         hidden:true,
                         dataIndex: 'doesNotRequireHireLocations'
                     },
                     {
                         text     : 'Same Bump On Premium Days',
                         width:200,
                         hidden:true,
                         dataIndex: 'sameBumpOnPremiumDays'
                     },
                     {
                         text     : 'NDB Allowed',
                         width:100,
                         hidden:true,
                         dataIndex: 'ndbAllowed'
                     },
                     {
                         text     : 'Force Prem Ot Based 10',
                         width:200,
                         hidden:true,
                         dataIndex: 'isForcePremOtBased10'
                     },
                     {
                         text     : 'Hide Drive Time',
                         width:150,
                         hidden:true,
                         dataIndex: 'isHideDriveTime'
                     },
                     {
                         text     : 'Half Day Allowed',
                         width:150,
                         hidden:true,
                         dataIndex: 'isHalfDayAllowed'
                     },
                     {
                         text     : 'Is Non Union',
                         width:100,
                         hidden:true,
                         dataIndex: 'isNonUnion'
                     }
                     
                     ],
        	bind:{
        		store:'{setUpContractsList}'
        	},
        	flex:1
        	,
        	listeners:{
        		selectionchange:'onContractsSelect'
        	}
        	},
        {
			xtype:'setupcontractsform',
			region:'south',
			url:'contractController/saveOrUpdateContract',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			isDuplicateBtn:false,
			reference:'setupcontractsform'
		}
       
       ]
});