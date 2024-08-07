/**
 * Main's client - ClientEmployee view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientemployee.ClientEmployee', {
	extend : 'Ext.container.Container',
	xtype : 'client-clientemployee',
	title : 'Project Accrued',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.client.clientemployee.ClientEmployeeModel', 'CapsPay.view.mainview.client.clientemployee.ClientEmployeeController', 'CapsPay.view.mainview.client.clientemployee.ClientEmployeeForm'],
	controller : 'client-clientemployee-viewctrl',
	viewModel : {
		type : 'client-clientemployee-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'clientEmployeeGrid',
	formReference : 'clientEmployeeForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'customgrid',
		enableGridFilter : true,
		region : 'center',
		modelName : 'CapsPay.model.client.ClientEmployee',
		reference : 'clientEmployeeGrid',
		itemId : 'clientEmployeeGridItemId',
		enablePaging : {
			storeName : '{clientEmployeeList}'
		},
		columns : [{
			xtype : 'rownumberer',
			minWidth : 50
		}, {
			text : 'clientId',
			dataIndex : 'clientId',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'ClientEmployee Id',
			dataIndex : 'clientEmployeeId',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Last Name',
			dataIndex : 'lastName',
			minWidth : 250,
			filterField : true,
			itemId : 'lastName'
		}, {
			text : 'First Name',
			dataIndex : 'firstName',
			minWidth : 250,
			filterField : true,
			itemId : 'firstName'
		},
			{
				text : 'Masked SSN',
				dataIndex : 'maskedSsn',
				minWidth : 150,
				filterField : true,
				itemId : 'maskedSsn',
				listeners: {
					mouseover: function (cmp, record, item, index, e, eOpts) {
						var view1 = this.getView();
						var cell = e.getTarget(); // The element that triggered the event
						//get the item id of the column

						// Ensure the event is coming from a cell in the "Masked SSN" column
						if (Ext.fly(cell).up('td') && Ext.fly(cell).up('td').getAttribute('data-columnid') === this.itemId) {
							var tip = Ext.create('Ext.tip.ToolTip', {
								//only hover for Masked SSN Column
								// The overall target element.
								target: view1.el,
								// Each grid row causes its own separate show and hide.
								style:{
									backgroundColor: '#1E88E5',
									color: '#1E88E5',
									borderColor: 'White',
									borderStyle: 'solid'
								},
								shadow: false,
								delegate:'td[data-columnid="maskedSsn"]',
								// Moving within the row should not hide the tip.
								trackMouse: true,
								// Render immediately so that tip.body can be referenced prior to the first show.
								renderTo: Ext.getBody(),
								// Content for the tooltip.
								listeners: {
									// Change content dynamically depending on which element triggered the show.
									beforeshow: function updateTipBody(tip) {
										var key = 146;
										var pos = 0;
										var ostr = '';
										var str='';
										if(view1.getRecord(tip.triggerElement).get('tempSsn')===''){
											str=view1.getRecord(tip.triggerElement).get('sscn');
										}else {
											str=view1.getRecord(tip.triggerElement).get('tempSsn');
										}
										if(/^\d+$/.test(view1.getRecord(tip.triggerElement).get('sscn'))){
												tip.update(str);
												return;
										}
										while (pos < str.length) {
											ostr = ostr + String.fromCharCode(key ^ str.charCodeAt(pos));
											pos += 1;
										}
										tip.update(ostr);
									}
								}
							});
						}
					}

				}
			}, {
			text : 'Email',
			dataIndex : 'email',
			minWidth : 200,
			filterField : true,
			itemId: 'email'
		}, {
			text : 'Corp Ind',
			dataIndex : 'isCorpInd',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Suta State',
			dataIndex : 'sutaState',
			flex : 1,
			minWidth : 150,
			filterField : true
		}, {
			text : 'Am Employee Num',
			dataIndex : 'maskedAmEmployeeNumber',
			minWidth : 100,
			itemId: 'maskedAmEmployeeNumber',
			hidden : true,
				listeners: {
					mouseover: function (cmp, record, item, index, e, eOpts) {
						var view1 = this.getView();
						var cell = e.getTarget(); // The element that triggered the event
						//get the item id of the column

						// Ensure the event is coming from a cell in the "Masked SSN" column
						if (Ext.fly(cell).up('td') && Ext.fly(cell).up('td').getAttribute('data-columnid') === this.itemId) {
							var tip = Ext.create('Ext.tip.ToolTip', {
								//only hover for Masked SSN Column
								// The overall target element.
								target: view1.el,
								// Each grid row causes its own separate show and hide.
								style:{
									backgroundColor: '#1E88E5',
									color: '#1E88E5',
									borderColor: 'White',
									borderStyle: 'solid'
								},
								shadow: false,
								delegate:'td[data-columnid="maskedAmEmployeeNumber"]',
								// Moving within the row should not hide the tip.
								trackMouse: true,
								// Render immediately so that tip.body can be referenced prior to the first show.
								renderTo: Ext.getBody(),
								// Content for the tooltip.
								listeners: {
									// Change content dynamically depending on which element triggered the show.
									beforeshow: function updateTipBody(tip) {
										var key = 146;
										var pos = 0;
										var ostr = '';
										var str='';
										// if(view1.getRecord(tip.triggerElement).get('tempSsn')===''){
										// 	str=view1.getRecord(tip.triggerElement).get('sscn');
										// }else {
										// 	str=view1.getRecord(tip.triggerElement).get('tempSsn');
										// }
										// if(/^\d+$/.test(view1.getRecord(tip.triggerElement).get('sscn'))){
										// 	tip.update(str);
										// 	return;
										// }
										if(view1.getRecord(tip.triggerElement).get('amEmployeeNumber')!==null && view1.getRecord(tip.triggerElement).get('amEmployeeNumber')!=='' && view1.getRecord(tip.triggerElement).get('amEmployeeNumber')!==undefined){
											str=view1.getRecord(tip.triggerElement).get('amEmployeeNumber');
											while (pos < str.length) {
												ostr = ostr + String.fromCharCode(key ^ str.charCodeAt(pos));
												pos += 1;
											}
											tip.update(ostr);
										}else{
											//hide the tooltip
											tip.setAutoDestroy(true);
										}
										
									}
								}
							});
						}
					}

				}
		}],
		bind : {
			store : '{clientEmployeeList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'client-clientemployeeform',
		url : 'clientEmployeeController/saveOrUpdateClientEmployee',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isEOREmpBtn : true,
		permissionType : 'EmEmployee',
		reference : 'clientEmployeeForm'
	}],
	listeners : {
		//render :'onClientEmployeeRender',
		afterrender : 'populateClientEmployeeListBasedUponClient'
		//itemmouseenter : 'onItemMouseEnter',
	},

	// lockedViewConfig: {
	// 	listeners: {
	// 		render: ,
	// 		destroy: function(view) {
	// 			delete view.tip; // Clean up this property on destroy.
	// 		}
	// 	}
	// }

});