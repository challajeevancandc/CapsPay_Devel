/**
 * Main -> EOR - consolidate detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.consolidate.Consolidate', {
	extend : 'Ext.container.Container',
	xtype : 'main-eor-consolidate',
	title : 'Consolidate',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.eor.consolidate.ConsolidateController',
			'CapsPay.view.mainview.eor.consolidate.ConsolidateModel',
			'CapsPay.view.mainview.eor.consolidate.ConsolidateForm',
			'CapsPay.view.common.CustomGrid' ],
	controller : 'main-eor-consolidate-viewctrl',
	viewModel : {
		type : 'main-eor-consolidate-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'consolidateListGrid',
	formReference : 'consolidateForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		isAllowGridClearFilter : false,
		titleText:'Select Batches to consolidate',
		dockedItems: [{
		    xtype: 'toolbar',
		    bodyPadding: 5,
		    dock: 'top',
		    layout:'column',
		    defaults:{
		    	margin:'0 0 0 10',
		    	xtype:'container',
		    	layout:{
            		type:'vbox',
            		align:'stretch',
            		pack:'start'
            	}
		    },
		    items: [
		            {
		            	columnWidth:.25,
		            	maxWidth:250,
		            	items:[{
		            		xtype:'combo',
		            		fieldLabel:'Invoice Office',
		            		valueField:'id',
		            		displayField:'value',
		            		queryMode:'local',
		            		bind:{
		            			store:'{officeList}'
		            		}
		            	},{
		            		xtype:'checkbox',
		            		fieldLabel:'All Users',
		            		inputValue:1,
		            		uncheckedValue:0,
		            		reference:'cbAllUsers'
		            	}]
		            },{
		            	columnWidth:.15,
		            	maxWidth:130,
		            	defaults:{
		            		inputValue:1,
		            		uncheckedValue:0,
		            	},
		            	items:[{
		            		xtype:'checkbox',
		            		fieldLabel:'All Clients',
		            		reference:'cbAllClients'
		            	},{
		            		xtype:'checkbox',
		            		fieldLabel:'All Projects',
		            		reference:'cbAllProjects'
		            	}]
		            },
		            {
		            	columnWidth:.25,
		            	maxWidth:250,
		            	items:[{
		            		xtype:'combo',
		            		fieldLabel:'Client Parent',
		            		valueField:'id',
		            		displayField:'value',
		            		queryMode:'local',
		            		listConfig:{
		            			minWidth:300
		            		},
		            		bind:{
		            			store:'{clientParentList}'
		            		}
		            	},{
		            		xtype:'combo',
		            		fieldLabel:'Billing Pool',
		            		valueField:'id',
		            		displayField:'value',
		            		queryMode:'local',
		            		listConfig:{
		            			minWidth:300
		            		},
		            		bind:{
		            			store:'{billingPoolList}'
		            		}
		            	}]
		            	},
		            	{
			            	columnWidth:.20,
			            	maxWidth:210,
			            	items:[{
			            		xtype:'datefield',
			            		fieldLabel:'From Due Date',
			            		format:Helper.getDefaultDateFormat(), //'m/d/Y'
			            		value:new Date(),
			            		reference:'fromDate'
			            	},{
			            		xtype:'datefield',
			            		fieldLabel:'To Due Date',
			            		format:Helper.getDefaultDateFormat(),
			            		value:new Date(),
			            		reference:'toDate'
			            	}]
			            	},
			            	{
				            	columnWidth:.15,
				            	layout:{
				            		type:'vbox',
				            		pack:'start'
				            	},
				            	items:[{
				            		xtype:'button',
				            		text:'Search',
				            		handler:'onConsolidateSearchBtnClick'
				            	},{
				            		xtype:'button',
				            		margin:'5 0 0 0',
				            		text : 'Clear Filter',
									iconCls : 'clearFilter-icon',
									iconAlign : 'left',
									scale : 'small',
				            		handler:'onConsolidateClearFilterBtnClick'
				            	}]
				            	}
		    ]
		}],
		selType : 'checkboxmodel', // for checkbox selection model
		enablePaging : {
			storeName : '{consolidateBatchList}'
		},
		reference : 'consolidateListGrid',
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Process Office',
			minWidth : 120,
			hideable : false,
			dataIndex : 'officeName'
		}, {
			text : 'Client',
			minWidth : 200,
			flex : 1,
			hideable : false,
			dataIndex : 'clientName'
		}, {
			text : 'IdClient',
			minWidth : 100,
			hidden : true,
			dataIndex : 'idClient'
		}, {
			text : 'Project',
			minWidth : 200,
			hideable : false,
			dataIndex : 'projectName'
		}, {
			text : 'IdProject',
			minWidth : 120,
			hidden : true,
			dataIndex : 'idProject'
		}, {
			text : 'Batch Num',
			minWidth : 150,
			hideable : false,
			dataIndex : 'idBatch'
		}, {
			text : 'Batch Type',
			minWidth : 100,
			hideable : false,
			hidden : (Helper.getIsClientUser() == true) ? true : false,
			dataIndex : 'batchType'
		}, {
			text : 'Batch Description',
			minWidth : 200,
			hidden : true,
			dataIndex : 'batchDescription'
		}, {
			text : 'Batch Status',
			minWidth : 100,
			hideable : false,
			renderer : this.renderBatchStatus,
			dataIndex : 'batchStatus'
		}, {
			text : 'Client Parent',
			minWidth : 100,
			hidden : true,
			dataIndex : 'clientParent'
		}, {
			text : 'Billing Pool',
			minWidth : 100,
			hidden : true,
			dataIndex : 'billingPool'
		}, {
			text : 'Work Start Date',
			minWidth : 120,
			hideable : false,
			dataIndex : 'workStartDate'
		}, {
			text : 'Timecards',
			minWidth : 100,
			hideable : false,
			dataIndex : 'noOfTimecards'
		}, {
			text : 'Notes',
			minWidth : 100,
			hidden : (Helper.getIsClientUser() == true) ? true : false,
			dataIndex : 'note'
		}, {
			text : 'IdOffice',
			minWidth : 100,
			hidden : true,
			dataIndex : 'idOffice'
		}, {
			text : 'IdOfficeInvoice',
			minWidth : 150,
			hidden : true,
			dataIndex : 'idOfficeInvoice'
		}, {
			text : 'WageBasePerClient',
			minWidth : 150,
			hidden : true,
			dataIndex : 'wageBasePerClient'
		} ],
		bind : {
			store : '{consolidateBatchList}'
		},
		flex : 3
	}, {
		xtype : 'main-eor-consolidateForm',
		tbar:[{
			xtype:'button',
			text:'Clear',
			handler:'onClearBtnClick'
		},
		{
			xtype:'button',
			text:'Notes',
			handler:'onNotesBtnClick'
		},
		{
			xtype:'button',
			text:'Refresh',
			handler:'onRefreshBtnClick'
		}],
		region : 'south',
		url : '',
		flex : 1,
		maxHeight:100,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		//isSaveBtn : false,
		reference : 'consolidateForm'
	}

	],
	listeners:{
		beforerender:'checkPreviledgeBeforeRender'
	}
});