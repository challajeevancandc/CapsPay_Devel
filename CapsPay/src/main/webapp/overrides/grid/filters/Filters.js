						Ext.override('Ext.overrides.grid.filters.Filters', {
						override : 'Ext.grid.filters.Filters',
						onCheckChange : function(item,
													value) {
												// Locking grids must lookup the
												// correct grid.
												var parentTable = this.isLocked ? item
														.up('tablepanel')
														: this.grid, filter = this
														.getMenuFilter(parentTable.headerCt);

												filter.setActive(value);

												// code modification to enable
												// or disable the clear filter
												// button
												var btn = this
														.findClearFilterBtn();
												if (this.grid.store
														.isFiltered()) {
													if (btn != null) {
														btn.enable();
													}
												} else {
													if (btn != null) {
														btn.disable();
													}
												}
												// eof clear filter button code

											},
											findClearFilterBtn : function() {

												var clearFilterBtn = null;
												// find tabpanel
												var tabPanel = Ext.ComponentQuery
														.query('#centerTabPanelItemId')[0];
												if (tabPanel.getActiveTab()
														|| tabPanel.items.items.length == 1) {
													// find the clear filter
													// button
													if (tabPanel.items.items.length == 1) {
														clearFilterBtn = Ext.ComponentQuery
																.query(
																		'button[text="Clear Filter"]',
																		tabPanel.items.items[0])[0];
													} else {
														clearFilterBtn = Ext.ComponentQuery
																.query(
																		'button[text="Clear Filter"]',
																		tabPanel
																				.getActiveTab())[0];
													}

													//clearFilterBtn.disable();
												}
												return clearFilterBtn;
											}
										});