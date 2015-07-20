/**
 * Admin's rules - Rest Violation Rules viewmodel
 * 
 * @author svangara
 * 
 */
Ext
		.define(
				'CapsPay.view.rules.restviolationrules.RestViolationRulesModel',
				{
					extend : 'Ext.app.ViewModel',
					requires : [ 'CapsPay.model.rules.RestViolationRules' ],
					alias : 'viewmodel.rules-restviolationrules-viewmodel',
					stores : {
						/* RestViolationRules store declaration */
						restViolationRulesList : {
							model : 'CapsPay.model.rules.RestViolationRules',
							autoLoad : false,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : '',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},

						// for RV Multiplier Cap Combo list
						rvMultiplierCapList : {
							fields : [ 'rvMultiplierCap', 'rvMultiplierCapDesc' ],
							data : [ {
								"rvMultiplierCap" : "0",
								"rvMultiplierCapDesc" : " "
							}, {
								"rvMultiplierCap" : "100",
								"rvMultiplierCapDesc" : "1X"
							}, {
								"rvMultiplierCap" : "150",
								"rvMultiplierCapDesc" : "1.5X"
							}, {
								"rvMultiplierCap" : "200",
								"rvMultiplierCapDesc" : "2X"
							}, {
								"rvMultiplierCap" : "250",
								"rvMultiplierCapDesc" : "2.5X"
							}, {
								"rvMultiplierCap" : "300",
								"rvMultiplierCapDesc" : "3X"
							}, {
								"rvMultiplierCap" : "350",
								"rvMultiplierCapDesc" : "3.5X"
							}, {
								"rvMultiplierCap" : "400",
								"rvMultiplierCapDesc" : "4X"
							}
							// ...
							]
						},
						// for Rest Violation Duration Combo list
						restViolationDurationList : {
							fields : [ 'duration', 'durationDesc' ],
							data : [
									{
										"duration" : "N/A",
										"durationDesc" : "N/A"
									},
									{
										"duration" : "INVADED",
										"durationDesc" : "INVADED - Penalty calculated on Invaded time"
									},
									{
										"duration" : "INVADED R",
										"durationDesc" : "INVADED R - Penalty calculated on Invaded time rounded to full hour"
									},
									{
										"duration" : "INVADEDDIF",
										"durationDesc" : "INVADEDDIF - Penalty calculated on Invaded time minus any paid gross"
									},
									{
										"duration" : "INVADEDD R",
										"durationDesc" : "INVADEDD R - Penalty calculated on Invaded time rounded to full hour minus any paid gross"
									},
									{
										"duration" : "REST",
										"durationDesc" : "REST - Penalty calculated on time until a rest period is received"
									},
									{
										"duration" : "REST DIFF",
										"durationDesc" : "REST DIFF - Penalty calculated on time until a rest period is received minus any paid gross"
									}
							// ...
							]
						},
						// for Rest Violation Penalty Combo list
						restViolationPenaltyList : {
							fields : [ 'penalty', 'penaltyDesc' ],
							data : [
									{
										"penalty" : "0.5X",
										"penaltyDesc" : "0.5X - Half Regular Time"
									},
									{
										"penalty" : "1X",
										"penaltyDesc" : "1X - Regular Time"
									},
									{
										"penalty" : "1.5X",
										"penaltyDesc" : "1.5X - Time and a Half"
									},
									{
										"penalty" : "2X",
										"penaltyDesc" : "2X - Double Time"
									},
									{
										"penalty" : "2.5X",
										"penaltyDesc" : "2.5X - Two and a Half"
									},
									{
										"penalty" : "3X",
										"penaltyDesc" : "3X - Triple Time"
									},
									{
										"penalty" : "SCALE 3.3X",
										"penaltyDesc" : "3.3X - Hourly Scale Rate"
									},
									{
										"penalty" : "OT 0.3333X",
										"penaltyDesc" : "OT 0.3333X - 1/3 OT Rate"
									},
									{
										"penalty" : "DAY 0.25X",
										"penaltyDesc" : "DAY 0.25X - 1/4 Day's Pay"
									},
									{
										"penalty" : "DAY 0.5X",
										"penaltyDesc" : "DAY 0.5X - 1/2 Day's Pay"
									},
									{
										"penalty" : "DAY 1X",
										"penaltyDesc" : "DAY 1X - Day's Pay"
									},
									{
										"penalty" : "NEG 15%",
										"penaltyDesc" : "NEG 15% - 15 percent of Negotiated Rate"
									},
									{
										"penalty" : "MC 15%",
										"penaltyDesc" : "MC 15% - 15 percent of Minimum Call Hours @ Scale Rate"
									},
									{
										"penalty" : "PREM1X",
										"penaltyDesc" : "PREM1X - Regular Time @ Premium Overtime Rate"
									},
									{
										"penalty" : "PREM3X",
										"penaltyDesc" : "PREM3X - Triple Premium (11/10) Time"
									},
									{
										"penalty" : "PREV MULT",
										"penaltyDesc" : "PREV MULT - Use previous Day's Multiplier, but current Day's Rate"
									},
									{
										"penalty" : "PREVMULT-1",
										"penaltyDesc" : "PREVMULT-1 - Use previous Day's Rate and Multiplier - 1X"
									},
									{
										"penalty" : "PREV RATE",
										"penaltyDesc" : "PREV RATE - Use previous Day's Multiplier and Rate"
									},
									{
										"penalty" : "PREV+1x",
										"penaltyDesc" : "PREV+1x - Use previous Day's Multiplier plus 1X and Rate"
									},
									{
										"penalty" : "PREV+1.5x",
										"penaltyDesc" : "PREV+1.5x - Use previous Day's Multiplier plus 1.5X and Rate"
									},
									{
										"penalty" : "PREV+GRID",
										"penaltyDesc" : "PREV+GRID - Use previous Day's Rate and current Day's Multiplier"
									},
									{
										"penalty" : "PREVXGRD+1",
										"penaltyDesc" : "PREVXGRD+1 - Use previous Day's Multiplier times current Day's Multiplier plus 1"
									}
							// ...
							]
						}
					/* declaration end */
					}
				});