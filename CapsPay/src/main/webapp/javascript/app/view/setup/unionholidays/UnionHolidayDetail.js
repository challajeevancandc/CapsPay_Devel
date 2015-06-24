/**
 * Setup-Union holiday detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.unionholidays.UnionHolidayDetail',{
	extend:'Ext.container.Container',
	xtype:'setup-unionholidaysdetail',
	title:'Union Holidays',
	requires:[
	          'Ext.container.Container',
	          'Ext.grid.filters.Filters',
	          'CapsPay.view.setup.unionholidays.UnionHolidayDetailController',
	          'CapsPay.view.setup.unionholidays.UnionHolidayDetailModel',
	          'CapsPay.view.setup.unionholidays.UnionHolidayForm'
	          ],
	controller:'setupunionholidaydetailctrl',
	viewModel:{
		type:'setupunionholidaydetailviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'customgrid',
	formObjXtype:'setupunionholidayform',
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
        	titleText:'Union Holidays',
        	
			 /* tbar : [ { xtype : 'combo', fieldLabel :
			  'Contract Name', valueField : 'id',
			  maxWidth:450,
			  displayField : 'contractName', emptyText :
			  'Select Contract...', reference :
			  'gridContractUnionHolidayCmb', queryMode :
			  'local', width : '50%', listConfig : {
			  minWidth : 300 }, bind : { store :
			  '{contractList}' }, listeners : { select :
			  'onContractSelect' }
			   }, { xtype : 'combo', fieldLabel : 'Union  Local',
				   maxWidth:250,
				   bind:{
			  store:'{setupContractUnionLocals}' },
			  valueField:'id', displayField:'value',
			  queryMode:'local', name : 'unionLocal', width :
			  '25%' } ],*/
			

			dockedItems : [ {
				xtype : 'toolbar',
				dock : 'top',
				layout : 'anchor',
				items : [
						{
							xtype : 'combo',
							fieldLabel : 'Contract Name',
							valueField : 'id',
							displayField : 'contractName',
							emptyText : 'Select Contract...',
							reference : 'gridContractUnionHolidayCmb',
							queryMode : 'local',
							width : '50%',
							maxWidth:450,
							listConfig : {
								minWidth : 300
							},
							bind : {
								store : '{contractList}'
							},
							listeners : {
								select : 'onContractSelect'
							}

						},
						{
							xtype : 'combo',
							padding : '5 5 0 0',
							fieldLabel : 'Union Local',
							bind : {
								store : '{setupContractUnionLocals}'
							},
							valueField : 'id',
							displayField : 'value',
							queryMode : 'local',
							name : 'unionLocal',
							width : '25%',
							maxWidth:250
						} ]
			} ],
       	    columns: [
       	           {xtype: 'rownumberer',width:40},
                     {
                         text     : 'IdUnionHoliday',
                         flex     : 1,
                         hidden:true,
                         minWidth:100,
                         flex:1,
                         dataIndex: 'idUnionHoliday'
                     },
                     {
                         text     : 'Holiday Code',
                         minWidth:300,
                         flex:1,
                         dataIndex: 'holidayCode'
                     },
                     {
                         text     : 'Holiday Name',
                         minWidth:300,
                         flex:1,
                         dataIndex: 'holidayName'
                     },
                     {
                         text     : 'IdContract',
                         minWidth:100,
                         hidden:true,
                         flex:1,
                         dataIndex: 'idContract'
                     },
                     {
                         text     : 'IdUnionLocal',
                         minWidth:100,
                         hidden:true,
                         flex:1,
                         dataIndex: 'idUnionLocal'
                     },
                     {
                         text     : 'IdHolidayDef',
                         minWidth:100,
                         hidden:true,
                         flex:1,
                         dataIndex: 'idHolidayDef'
                     },
                     {
                         text     : 'updateDateTime',
                         minWidth:130,
                         hidden:true,
                         flex:1,
                         dataIndex: 'updateDateTime'
                     },
                     {
                         text     : 'Update User',
                         minWidth:130,
                         hidden:true,
                         flex:1,
                         dataIndex: 'updateUser'
                     },
                     {
                         text     : 'Update Count',
                         minWidth:130,
                         hidden:true,
                         flex:1,
                         dataIndex: 'updateCount'
                     }
                     ],
        	bind:{
        		store:'{setupUnionHolidaysList}'
        	},
        	flex:1
        	,
        	listeners:{
        		itemclick:'onUnionHolidaySelect'
        	}
        	},
        {
			xtype:'setupunionholidayform',
			region:'south',
			url:'',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			isCopyBtn:false,
			reference:'setupunionholidayform'
		}
       
       ]
});