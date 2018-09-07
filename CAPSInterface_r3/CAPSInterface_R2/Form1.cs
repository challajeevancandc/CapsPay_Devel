//#define SEND_EMAIL
#define DEBUG_MODE
using System;
using System.IO;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
// using System.Linq;
using System.Text;
using System.Windows.Forms;
using Excel;
using LumenWorks.Framework.IO.Csv;
// using Microsoft.SqlServer.Management.Smo;
using System.Security.Principal;
using OfficeOpenXml;   // this is for EPPlus


// using System.Security.Principal.WindowsPrincipal

namespace CAPSCSVInterface
{
    public partial class frmManualInterface : Form
    {
        String ClientId = String.Empty;
        String ClientName = String.Empty;
        String ProjectId = String.Empty;
        String ProjectName = String.Empty;
        String ContractId = String.Empty;
        String ContractName = String.Empty;
        String WorkStreet = String.Empty;
        String WorkCity = String.Empty;
        String WorkState = String.Empty;
        String WorkZip = String.Empty;
        String WorkCountry = String.Empty;
        String ProjectLocation = String.Empty;
        int idEor = 0;
        CVenueInterface cvi = new CVenueInterface();

        int m_WidthOffset, m_HeightOffset;

        string strAMConnectionString = String.Empty;
        string m_ImportFile = "";
        string m_InterfaceType = ""; // timecard, employee, generic
        string m_InputFormat = ""; // Coachella CSV, Coachella Excel, MasterMind CSV, JD EDWARDS CSV
        DataTable dtReadServerList = new DataTable();
        DataTable dtWriteServerList = new DataTable();
        DataTable m_dtCostCodes = new DataTable();
        int m_A = 0;
        string m_UserName = String.Empty;

        public int a
        {
            set
            {
                m_A = value;
            }
            get
            {
                return m_A;
            }
        }

        public string username
        {
            set
            {
                m_UserName = value;
            }
            get
            {
                return m_UserName;
            }
        }



      public DataTable dtCostCodes
      {
            set
            {
                m_dtCostCodes = value;
            }
            get
            {
                return m_dtCostCodes;
            }
        }

      public void BarryFialkUpdate()
      {

      }
/*
        string[] formats = {"yyyy/MM/dd", "yyyy/M/d", "MM/dd/yyyy", "M/d/yyyy", "M/d/yyyy h:mm:ss tt", "M/d/yyyy h:mm tt", 
                   "MM/dd/yyyy hh:mm:ss", "M/d/yyyy h:mm:ss", 
                   "M/d/yyyy hh:mm tt", "M/d/yyyy hh tt", 
                   "M/d/yyyy h:mm", "M/d/yyyy h:mm", 
                   "MM/dd/yyyy hh:mm", "M/dd/yyyy hh:mm"};
*/

        // Note: When looking up the 
        DataTable dt;
        DataTable dtInput;
        DataTable dtOutput;
        DataTable dtContractList;
        DataTable dtProjectList;
        DataTable dtCompanyList;
        DataTable dtTimeSheets;
        DataTable dtOriginal;
        DataTable dtIncomingInterfaceList;
        DataTable dtIncomingInterfaceColumnMapping;
        DataTable m_CostCodes;

        public string InterfaceType
        {
            set
            {
                m_InterfaceType = value;
            }
            get
            {
                return m_InterfaceType;
            }
        }

        public string InputFormat
        {
            set
            {
                m_InputFormat = value.Trim();
            }
            get
            {
                return m_InputFormat.Trim();
            }
        }




        public DataTable CostCodes
        {
            set
            {
                m_CostCodes = value;
            }
            get
            {
                return m_CostCodes;
            }
        }

        delegate void SetTextCallback(string text);

        private void SetText(string text)
        {
            // InvokeRequired required compares the thread ID of the
            // calling thread to the thread ID of the creating thread.
            // If these threads are different, it returns true.
            if (this.statusStrip1.InvokeRequired)
            {
                SetTextCallback d = new SetTextCallback(SetText);
                this.Invoke(d, new object[] { text });
            }
            else
            {
                tsslReadDatabase.Text = text;
            }
        }

        int ComboBoxDropDownWidth(ComboBox myCombo)
        {
            int maxWidth = 0, temp = 0;
            foreach (var obj in myCombo.Items)
            {
                temp = TextRenderer.MeasureText(obj.ToString(), myCombo.Font).Width;
                if (temp > maxWidth)
                {
                    maxWidth = temp;
                }
            }
            return maxWidth;
        }

        String[] GetDatabases(String strServerName)
        {
            List<string> lstDBnames = new List<string>();
            if (strServerName != null)
            {
                if (strServerName.Trim().Length > 0)
                {
                    if (strServerName.ToLower().Contains("el-db"))
                        lstDBnames.Add("caps_pay_payroll_PROD");
                    else if (strServerName.ToLower().Contains("dev"))
                        lstDBnames.Add("caps_pay_payroll_DEV");
                    else if (strServerName.ToLower().Contains("stg"))
                        lstDBnames.Add("caps_pay_payroll_STG");
                    else
                        lstDBnames.Add("caps_pay_payroll_TST");
                    // var server = new Microsoft.SqlServer.Management.Smo.Server(strServerName);
                    // foreach (Database db in server.Databases)
                    // {
                       // lstDBnames.Add(db.Name.ToString());
                    // }
                }
            }
            return (lstDBnames.ToArray());
        }

        String GetDatabase(String strToken)
        {
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            
            String strReturnValue = String.Empty;
            switch (strToken.ToUpper())
            {
                case "STAGE-02":
                case "STAGE":
                case "STAGING":
                case "STG":
                    strReturnValue = appSettings.DatabasePrefix.Trim() + appSettings.StageDBSuffix.Trim();
                    break;
                case "TEST-02":
                case "TEST":
                case "TESTING":
                case "TST":
                    strReturnValue = appSettings.DatabasePrefix.Trim() + appSettings.TestDBSuffix.Trim();
                    break;
                case "PROD-02":
                case "PROD":
                case "PRODUCTION":
                    strReturnValue =appSettings.DatabasePrefix.Trim() + appSettings.ProdDBSuffix.Trim();
                    break;
                case "DEV-02":
                case "DEV":
                case "DEVELOPMENT":
                case "DEVELOPER":
                    strReturnValue = appSettings.DatabasePrefix.Trim() + appSettings.DevDBSuffix.Trim();
                    break;
                case "REDESIGN-DEV":
                    strReturnValue = appSettings.DatabasePrefix.Trim() + appSettings.RedesignDevDBSuffix.Trim();
                    break;
                case "REDESIGN-TEST":
                    strReturnValue = appSettings.DatabasePrefix.Trim() + appSettings.RedesignTestDBSuffix.Trim();
                    break;
                case "REDESIGN-UAT":
                    strReturnValue = appSettings.DatabasePrefix.Trim() + appSettings.RedesignUATDBSuffix.Trim();
                    break;
                case "REDESIGN-STAGE":
                    strReturnValue = appSettings.DatabasePrefix.Trim() + appSettings.RedesignStageDBSuffix.Trim();
                    break;
                case "REDESIGN-PROD":
                    strReturnValue = appSettings.DatabasePrefix.Trim() + appSettings.RedesignProdDBSuffix.Trim();
                    break;

                default:
                    strReturnValue = String.Empty;
                    break;
            }
            return (strReturnValue);
        }


        String GetDatabaseServer(String strToken)
        {
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();

            String strReturnValue = String.Empty;
            switch (strToken.ToUpper())
            {
                case "REDESIGN-DEV":
                    strReturnValue = appSettings.REDESIGN_DEV_URL.TrimEnd();
                    cvi.SchemaFormat = appSettings.REDESIGN_DEV_SCHEMA_FORMAT;
                    cvi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLRedesignDev;
                    break;
                case "REDESIGN-TEST":
                    strReturnValue = appSettings.REDESIGN_TEST_URL.TrimEnd();
                    cvi.SchemaFormat = appSettings.REDESIGN_TEST_SCHEMA_FORMAT;
                    cvi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLRedesignTest;
                    break;
                case "REDESIGN-UAT":
                    strReturnValue = appSettings.REDESIGN_UAT_URL.TrimEnd();
                    cvi.SchemaFormat = appSettings.REDESIGN_UAT_SCHEMA_FORMAT;
                    cvi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLRedesignUAT;
                    break;
                case "REDESIGN-STAGE":
                    strReturnValue = appSettings.REDESIGN_STAGE_URL.TrimEnd();
                    cvi.SchemaFormat = appSettings.REDESIGN_STAGE_SCHEMA_FORMAT;
                    cvi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLResignStage;
                    break;
                case "REDESIGN-PROD":
                    strReturnValue = appSettings.REDESIGN_PROD_URL.TrimEnd();
                    cvi.SchemaFormat = appSettings.REDESIGN_PROD_SCHEMA_FORMAT;
                    cvi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLRedesignProd;
                    break;
                case "STAGE-02":
                case "STAGE":
                case "STAGING":
                case "STG":
                    strReturnValue = appSettings.StageDBServer.TrimEnd();
                    cvi.SchemaFormat = appSettings.STAGE_SCHEMA_FORMAT;
                    cvi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLStage;
                    break;
                case "TEST-02":
                case "TEST":
                case "TESTING":
                case "TST":
                    strReturnValue = appSettings.TestDBServer.TrimEnd();
                    cvi.SchemaFormat = appSettings.TEST_SCHEMA_FORMAT;
                    cvi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLTest;
                    break;
                case "PROD-02":
                case "PROD":
                case "PRODUCTION":
                    strReturnValue = appSettings.ProdDBServer.TrimEnd();
                    cvi.SchemaFormat = appSettings.PROD_SCHEMA_FORMAT;
                    cvi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLProduction;
                    break;
                case "DEV-02":
                case "DEV":
                case "DEVELOPMENT":
                case "DEVELOPER":
                    strReturnValue = appSettings.DevDBServer.TrimEnd();
                    cvi.SchemaFormat = appSettings.DEV_SCHEMA_FORMAT;
                    cvi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLDev;
                    break;
                case "REDESIGN":
                    strReturnValue = appSettings.DevDBServer.TrimEnd();
                    cvi.SchemaFormat = appSettings.DEV_SCHEMA_FORMAT;
                    cvi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLRedesignTest;
                    break;
                default:
                    strReturnValue = String.Empty;
                    cvi.SchemaFormat = appSettings.PROD_SCHEMA_FORMAT;
                    break;
            }
            return (strReturnValue);
        }

        public frmManualInterface()
        {
            InitializeComponent();
        }


        private DataTable GetCompanyList()
        {
            dtReadServerList.Clear();
            dtReadServerList.Columns.Add("display", Type.GetType("System.String"));
            dtReadServerList.Columns.Add("server", Type.GetType("System.String"));
            dtReadServerList.Columns.Add("database", Type.GetType("System.String"));

            dtReadServerList.Rows.Add(new Object[] { "PROD-02", "el-db-01\\CAPSPAY", "caps_pay_payroll_PROD" });
            dtReadServerList.Rows.Add(new Object[] { "STAGE-02", "El-sql-stg-01\\CAPSPAY", "caps_pay_payroll_STG" });
            dtReadServerList.Rows.Add(new Object[] { "TEST-02", "EL-SQL-QA-01\\CAPSPAY", "caps_pay_payroll_TST" });
            dtReadServerList.Rows.Add(new Object[] { "DEV-02", "el-sql-dev-01\\CAPSPAY", "caps_pay_payroll_DEV" });
            dtReadServerList.Rows.Add(new Object[] { "REDESIGN-PROD", @"EL-DB-01\CAPSPAY", "caps_pay_payroll_prod" });
            dtReadServerList.Rows.Add(new Object[] { "REDESIGN-STAGE", @"EL-CP2-SQL-STG\CAPSPAY", "caps_pay_payroll_Stage" });
            dtReadServerList.Rows.Add(new Object[] { "REDESIGN-UAT", @"EL-CP2-SQL-UAT\CAPSPAY", "caps_pay_payroll_UAT" });
            dtReadServerList.Rows.Add(new Object[] { "REDESIGN-TEST", @"EL-CP2-SQL-TEST\CAPSPAY", "caps_pay_payroll_Test" });
            dtReadServerList.Rows.Add(new Object[] { "REDESIGN-DEV", @"EL-CP2-SQL-DEV\CAPSPAY", "caps_pay_payroll_Dev_Redesign" });
            cmbReadServerList.DataSource = dtReadServerList;
            cmbReadServerList.DisplayMember = "display";
            cmbReadServerList.ValueMember = "server";

            dtWriteServerList = dtReadServerList.Copy();

            cmbWriteServerList.DataSource = dtWriteServerList;
            cmbWriteServerList.DisplayMember = "display";
            cmbWriteServerList.ValueMember = "server";
            

            for (int i = 0; i < dtReadServerList.Rows.Count; i++)
            {
                for (int j = 0; j < dtReadServerList.Columns.Count; j++)
                {
                    System.Console.WriteLine("row:{0} column:{1} value:{2}", (i + 1), dtReadServerList.Columns[j].ColumnName.ToString(), dtReadServerList.Rows[i][j].ToString());
                }
            }

            /*
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            if (appSettings.GetEORListingFromAM.ToString().Trim().ToUpper().Equals("TRUE"))
            {
                try
                {
                    if ((cmbReadServerList.Text.ToString().Trim().Length > 0) && !(cmbReadServerList.Text.Equals("System.Data.DataRowView")))
                    {
                        string strSQL = "SELECT ccompany, cdbname, ccompanyid, cidname FROM amwsys.dbo.amsyst WHERE cstatus='A' ORDER BY cidname";
                        System.Data.SqlClient.SqlConnection con = new System.Data.SqlClient.SqlConnection();
                        con.ConnectionString = appSettings.conDBServer.Replace("{0}", cmbReadServerList.Text.ToString().Trim()).Replace("{1}", "amwsys");
                        con.Open();
                        if (con.State == ConnectionState.Open)
                        {
                            System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                            cmd.CommandText = strSQL;
                            cmd.Connection = con;
                            System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                            dt.Load(reader);
                        }
                    }
                }
                catch (Exception ex8)
                {
                    MessageBox.Show("Error getting company list: " + ex8.Message);
                }
             
            }
             */
            return dtReadServerList;
        }


        private DataTable CreateEmptyWorkDetailTable()
        {
            DataTable dtOutput = new DataTable();
            dtOutput = cvi.AddMissingColumnsToTimecards(dtOutput);
            return (dtOutput);
        }


        private void LoadInterfaceUploadSettings()
        {


            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            // GetCompanyList();            
            cvi.WriteDatabase = this.GetDatabase(this.cmbWriteServerList.Text);
            cvi.WriteServer = this.GetDatabaseServer(this.cmbWriteServerList.Text);
            cvi.WriteUserId = appSettings.WriteUserId;
            cvi.WritePassword = appSettings.WritePassword;
            cvi.FileName = tbxExcelSpreadsheetToImport.Text.ToString().Trim();
            cvi.ReadDatabase = this.GetDatabase(this.cmbReadServerList.Text);
            cvi.ReadServer = this.GetDatabaseServer(this.cmbReadServerList.Text);
            cvi.ReadUserId = appSettings.ReadUserId;
            cvi.ReadPassword = appSettings.ReadPassword;
            cvi.ClientId = ClientId;
            cvi.ClientName = ClientName;
            cvi.ProjectName = ProjectName;
            cvi.ProjectId = ProjectId;
            cvi.ContractName = ContractName;
            cvi.ContractId = ContractId;
            cvi.WorkStreet = WorkStreet;
            cvi.WorkCity = WorkCity;
            cvi.WorkState = WorkState;
            cvi.WorkZip = WorkZip;
            cvi.WorkCountry = WorkCountry;
            cvi.PayPeriod = cbxPayPeriod.Text.Trim();
        
            if (cmbInputFormat.SelectedIndex > -1)
            {
                cvi.InputFormat = dtIncomingInterfaceList.Rows[cmbInputFormat.SelectedIndex]["idIncoming_interface"].ToString();
            }
            // cvi.TimeCards = (DataTable)dgvTransactionData.DataSource;
            // vi.GetProjectsInTimecards();

            if (cvi.WriteServer.ToLower().Contains("prod"))
            {
                cvi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLProduction;
                this.toolStripStatusLabel1.BackColor = Color.White;
            }
            else
            {
                if ((cvi.WriteServer.ToLower().Contains("test")) || (cvi.WriteServer.ToLower().Contains("tst")) )
                {
                    cvi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLTest;
                    this.toolStripStatusLabel1.BackColor = Color.White;
                }
                else
                {
                    if ((cvi.WriteServer.ToLower().Contains("stage")) || (cvi.WriteServer.ToLower().Contains("stg")))
                    {
                        cvi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLStage;
                        this.toolStripStatusLabel1.BackColor = Color.White;
                    }
                    else
                    {
                        cvi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLDev;
                        this.toolStripStatusLabel1.BackColor = Color.White;
                    }
                }
            }

            cvi.Description = "Timecard Upload";
            this.Text = ContractName + " (" + ContractId.ToString().Trim() + ") ";
            // cvi.InputTable = (DataTable)dgvEmployees.DataSource;
            // cvi.UploadEmployeeInfoCapsPayFormat((DataTable)dgvEmployees.DataSource);
            //cvi.CapsPayInvokeImporter();
        }

        private void SetEnabledState(int nLevel)
        {
            switch (nLevel)
            {
                case 0:
                    btnImportExcel.Enabled = false;
                    btnValidateImportFile.Enabled = false;
                    btnExceptions.Enabled = false;
                    btnSendToCapsPayStagingTables.Enabled = false;
                    break;
                case 1:
                    btnImportExcel.Enabled = true;
                    btnValidateImportFile.Enabled = false;
                    btnExceptions.Enabled = false;
                    btnSendToCapsPayStagingTables.Enabled = false;
                    break;
                case 2:
                    btnImportExcel.Enabled = true;
                    btnValidateImportFile.Enabled = true;
                    btnExceptions.Enabled = false;
                    btnSendToCapsPayStagingTables.Enabled = false;
                    break;
                case 3:
                    btnImportExcel.Enabled = true;
                    btnValidateImportFile.Enabled = true;
                    btnExceptions.Enabled = true;
                    btnSendToCapsPayStagingTables.Enabled = false;
                    break;
                case 4:
                    btnImportExcel.Enabled = true;
                    btnValidateImportFile.Enabled = true;
                    btnExceptions.Enabled = true;
                    btnSendToCapsPayStagingTables.Enabled = true;
                    break;
            }

        }

        private void ImportRoseQuarterStagehandsCSVTimecards(object sender, EventArgs e)
        {
            DataTable dtResults = RoseQuarterStagehandsTimecardCSVReader(tbxExcelSpreadsheetToImport.Text.Trim(), false);
            dgvTransactionData.DataSource = dtResults;
        }


        private void ImportCSV(object sender, EventArgs e)
        {
            SetEnabledState(1);
            try
            {
                /*
                StreamReader fInput = new StreamReader(tbxExcelSpreadsheetToImport.Text);
                CsvReader csv = new CsvReader(fInput, chkFirstRowContainsColumnNames.Checked);
                System.Console.Write(csv.FieldCount);
                dtInput = new DataTable();
                if (rbtnTimecards.Checked.Equals(true))
                    dtInput.TableName = "timecards";
                else if (rbtGeneric.Checked.Equals(true))
                    dtInput.TableName = "spreadsheet";
                else
                    dtInput.TableName = "employees";
                dtInput.Load(csv);
                fInput.Close();
                dtInput.Columns["SSN"].ColumnName = "SSN";
                SetEnabledState(2);
                */



                /*
                dtInput.Columns.Add("scale_rate", Type.GetType("System.Int32"));
                dtInput.Columns.Add("nunits", Type.GetType("System.Decimal"));
                dtInput.Columns.Add("pay_period", Type.GetType("System.String"));
                dtInput.Columns.Add("idContract", Type.GetType("System.Int32"));
                dtInput.Columns.Add("idClient", Type.GetType("System.Int32"));
                dtInput.Columns.Add("Client_Name", Type.GetType("System.String"));
                dtInput.Columns.Add("idProject", Type.GetType("System.Int32"));
                dtInput.Columns.Add("contract_name", Type.GetType("System.String"));
                dtInput.Columns.Add("Proj_Name", Type.GetType("System.String"));
                dtInput.Columns.Add("earnings_code", Type.GetType("System.String"));
                dtInput.Columns.Add("performance_type", Type.GetType("System.String"));
                dtInput.Columns.Add("worker_comp_type", Type.GetType("System.String"));
                dtInput.Columns.Add("Description", Type.GetType("System.String"));
                dtInput.Columns.Add("FileName", Type.GetType("System.String"));
                dtInput.Columns.Add("home_address_1", Type.GetType("System.String"));
                dtInput.Columns.Add("home_address_2", Type.GetType("System.String"));
                dtInput.Columns.Add("home_city", Type.GetType("System.String"));
                dtInput.Columns.Add("home_state", Type.GetType("System.String"));
                dtInput.Columns.Add("home_zip", Type.GetType("System.String"));
                dtInput.Columns.Add("home_country", Type.GetType("System.String"));
                dtInput.Columns.Add("project_city", Type.GetType("System.String"));
                dtInput.Columns.Add("project_state", Type.GetType("System.String"));
                dtInput.Columns.Add("project_zip", Type.GetType("System.String"));
                dtInput.Columns.Add("project_country", Type.GetType("System.String"));
                dtInput.Columns.Add("employee_status", Type.GetType("System.String"));
                dtInput.Columns.Add("project_location_status", Type.GetType("System.String"));
                dtInput.Columns.Add("occupation_status", Type.GetType("System.String"));
                */



                /*
                DataGridViewSelectedRowCollection rows = this.dgvContractList.SelectedRows;

                if (rows.Count > 0)
                {
                    ClientId = rows[0].Cells["idClient"].Value.ToString();
                    ClientName = rows[0].Cells["Client_Name"].Value.ToString();
                    ProjectId = rows[0].Cells["idProject"].Value.ToString();
                    ProjectName = rows[0].Cells["Proj_Name"].Value.ToString();
                    ContractId = "0";
                    ContractName = String.Empty;

                    if (rows[0].Cells["idContract"].Value != null)
                        ContractId = rows[0].Cells["idContract"].Value.ToString();
                    if (rows[0].Cells["Contract_Name"].Value != null)
                        ContractName = rows[0].Cells["Contract_Name"].Value.ToString();
                }
                else
                {
                    ClientId = "0";
                    ClientName = string.Empty;
                    ProjectId = "0";
                    ProjectName = String.Empty;
                    ContractId = "0";
                    ContractName = String.Empty;
                }

                if (WorkZip.Trim().Length < 1)
                {
                    try
                    {
                        DataTable dt = (DataTable)dgvProjectLocations.DataSource;
                        if (dt.Rows.Count > 0)
                        {
                            DataGridViewCellEventArgs args = new DataGridViewCellEventArgs(0, 0);
                            dgvProjectLocations_CellClick(sender, args);
                        }
                    }
                    catch (Exception ex9)
                    {
                        MessageBox.Show(ex9.Message);
                        System.Console.WriteLine(ex9.Source);
                        System.Console.WriteLine(ex9.StackTrace);
                        System.Console.WriteLine(ex9.InnerException);
                        System.Console.WriteLine(ex9.Message);
                    }
                }
                //CVenueInterface vi = new CVenueInterface();
                CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();

                cvi.FileName = tbxExcelSpreadsheetToImport.Text.ToString().Trim();
                cvi.ReadDatabase = this.cmbCPDatabaseList.Text;
                cvi.ReadServer = this.cmbCPServerList.Text;
                cvi.ReadUserId = appSettings.ReadUserId;
                cvi.ReadPassword = appSettings.ReadPassword;
                cvi.ClientId = ClientId;
                cvi.ClientName = ClientName;
                cvi.ProjectName = ProjectName;
                cvi.ProjectId = ProjectId;
                cvi.ContractName = ContractName;
                cvi.ContractId = ContractId;
                cvi.WorkStreet = WorkStreet;
                cvi.WorkCity = WorkCity;
                cvi.WorkState = WorkState;
                cvi.WorkZip = WorkZip;
                cvi.WorkCountry = WorkCountry;
                cvi.PayPeriod = cbxPayPeriod.Text.Trim();
                cvi.InputFormat = cmbInputFormat.Text.Trim();
                */
                dtInput = new DataTable();
                dtInput.CaseSensitive = false;

                if (cvi.InputFormat.Equals("LV-RIPC01-SM", StringComparison.InvariantCultureIgnoreCase))
                    dtInput = ReadCSV(tbxExcelSpreadsheetToImport.Text, "Union #", 0, true);
                else
                    dtInput = ReadCSV(tbxExcelSpreadsheetToImport.Text, chkFirstRowContainsColumnNames.Checked);
                /*
                dtInput = cvi.AddMissingColumnsToTimecards(dtInput);
                DataTable dtAdjusted = new DataTable();
                cvi.ProjectList = (DataTable) dgvProjectLocations.DataSource;
                cvi.ContractList = (DataTable) dgvContractList.DataSource;
                dtAdjusted = cvi.SetBasicProjectContractValues(dtInput);
                dtAdjusted = cvi.RenameWBColumnHeaders(dtAdjusted);
                
                dgvTransactionData.DataSource = dtAdjusted;
                dgvEmployees.DataSource = cvi.EmployeeList;
                
                dgvTransactionData.DataSource = dtAdjusted;
                */
                dgvTransactionData.DataSource = dtInput;
                // SetEnabledState(2); //changed back to 2 when out of dev
                SetEnabledState(4);
            }
            catch (Exception ex1)
            {
                MessageBox.Show("Error Importing CSV: " + ex1.Message);
            }
        }


        private void ImportExcel(object sender, EventArgs e)
        {
            double nExcelDateTime;
            string strExcelDateTime = "", strValidDateTime="";
            string strConvertedDateTime;
//            DataTable dt = new DataTable();
            DateTime dtValidDate;
            int nSheetNumberToUse = 0;
            Boolean bValidDate = false;
            if (this.tbxExcelSpreadsheetToImport.Text.ToString().Trim().Length == 0)
            {
                lblSpreadsheetToImport_Click(sender, e);
            }
            try
            {
                if (m_ImportFile.Length > 0)
                {
                    IExcelDataReader excelReader = null;
                    try
                    {
                        FileInfo fi = new FileInfo(m_ImportFile);
                        using (ExcelPackage excelPackage = new ExcelPackage(fi))
                        {
                            if (fi.Name.EndsWith("xlsx"))
                            {
                                if (excelPackage.Workbook.Worksheets.Count > 1)
                                {
                                    System.Windows.Forms.MessageBox.Show("There are " + excelPackage.Workbook.Worksheets.Count.ToString().Trim() + " worksheets in the Excel File");
                                    DataTable dtList = new DataTable();
                                    dtList.Columns.Add("selected", Type.GetType("System.Boolean"));
                                    dtList.Columns.Add("worksheet", Type.GetType("System.String"));
                                    for (int i = 0; i < excelPackage.Workbook.Worksheets.Count; i++)
                                    {
                                        DataRow newRow = dtList.NewRow();
                                        newRow["selected"] = false;
                                        newRow["worksheet"] = excelPackage.Workbook.Worksheets[i].Name;
                                        dtList.Rows.Add(newRow);
                                    }
                                    PickList frmPickList = new PickList();
                                    frmPickList.PickListItems = dtList;
                                    frmPickList.ShowDialog();
                                    for (int i = 0; i < dtList.Rows.Count; i++)
                                    {
                                        System.Console.WriteLine("input list={0}{1}", i, dtList.Rows[i]["selected"]);
                                        if (Convert.ToBoolean(dtList.Rows[i]["selected"]) == true)
                                        {
                                            nSheetNumberToUse = i;
                                        }

                                    }
                                    DataTable dtSheetToUse = frmPickList.PickListItems;
                                    for (int i = 0; i < dtSheetToUse.Rows.Count; i++)
                                    {
                                        System.Console.WriteLine("output list={0}{1}", i, dtSheetToUse.Rows[i]["selected"]);
                                    }
                                }
                                else
                                    nSheetNumberToUse = 1;
                                ExcelWorksheet workSheet = excelPackage.Workbook.Worksheets[nSheetNumberToUse];
                                ExcelCellAddress startCell = workSheet.Dimension.Start;
                                ExcelCellAddress endCell = workSheet.Dimension.End;
                                dtInput = new DataTable();
                                // create all the needed DataColumn
                                for (int col = startCell.Column; col <= endCell.Column; col++)
                                {
                                    try
                                    {
                                        if (this.chkFirstRowContainsColumnNames.Checked.Equals(true))
                                            dtInput.Columns.Add(workSheet.Cells[startCell.Row, col].Value.ToString());
                                        else
                                            dtInput.Columns.Add(col.ToString());
                                    }
                                    catch (Exception exAddColumnHeaders)
                                    {
                                        dtInput.Columns.Add("column_" + col.ToString());
                                        System.Console.WriteLine(exAddColumnHeaders.Source);
                                        System.Console.WriteLine(exAddColumnHeaders.Message);
                                        System.Console.WriteLine(exAddColumnHeaders.InnerException);
                                    }
                                }

                                // place all the data into DataTable
                                // (this.chkFirstRowContainsColumnNames.Checked.Equals(true) ? 1 : 0)
                                for (int row = startCell.Row + (this.chkFirstRowContainsColumnNames.Checked.Equals(true) ? 1 : 0); row <= endCell.Row; row++)
                                {
                                    try
                                    {
                                        DataRow dr = dtInput.NewRow();
                                        int x = 0;
                                        for (int col = startCell.Column; col <= endCell.Column; col++)
                                        {
                                            dr[x++] = workSheet.Cells[row, col].Value;
                                        }
                                        dtInput.Rows.Add(dr);
                                    }
                                    catch (Exception exAddColumnHeaders)
                                    {
                                        System.Console.WriteLine(exAddColumnHeaders.Source);
                                        System.Console.WriteLine(exAddColumnHeaders.Message);
                                        System.Console.WriteLine(exAddColumnHeaders.InnerException);
                                    }

                                }
                            }
                        }

                    }
                    catch (Exception exExcel)
                    {
                        if ((m_ImportFile.EndsWith(".xlsx") || (m_ImportFile.EndsWith(".xlsx"))))
                        {
                            // excelReader = ExcelReaderFactory.CreateBinaryReader(stream);
                            // FileInfo existingFile = new FileInfo(m_ImportFile);
                            // using (ExcelPackage package = new ExcelPackage(existingFile))
                            // {
                            // get the first worksheet in the workbook
                            // ExcelWorksheet worksheet = package.Workbook.Worksheets[1];
                            // System.Console.WriteLine("columns x rows = {0} x {1}\n", worksheet.Dimension.End.Column, worksheet.Dimension.End.Row);
                            FileStream stream = File.Open(m_ImportFile, FileMode.Open, FileAccess.Read);
                            excelReader = ExcelReaderFactory.CreateOpenXmlReader(stream);


                            // } // the using statement automatically calls Dispose() which closes the package.

                        }
                        else if (m_ImportFile.EndsWith(".xml"))
                        {
                            //2. Reading from a OpenXml Excel file (2007 format; *.xlsx)
                            FileStream stream = File.Open(m_ImportFile, FileMode.Open, FileAccess.Read);
                            excelReader = ExcelReaderFactory.CreateOpenXmlReader(stream);
                        }
                        else
                        {
                            FileStream stream = File.Open(m_ImportFile, FileMode.Open, FileAccess.Read);
                            excelReader = ExcelReaderFactory.CreateBinaryReader(stream);
                        }
                        if (chkFirstRowContainsColumnNames.Checked.Equals(true)) excelReader.IsFirstRowAsColumnNames = true;
                        DataSet result = excelReader.AsDataSet();
                        DataTableCollection dtc = result.Tables;
                        System.Console.WriteLine("Namespace={0}", result.Namespace);
                        System.Console.WriteLine("dtc.Count={0}", dtc.Count);
                        if (dtc.Count > 1)
                        {
                            System.Windows.Forms.MessageBox.Show("There are " + dtc.Count.ToString().Trim() + " worksheets in the Excel File");
                            DataTable dtList = new DataTable();
                            dtList.Columns.Add("selected", Type.GetType("System.Boolean"));
                            dtList.Columns.Add("worksheet", Type.GetType("System.String"));
                            for (int i = 0; i < dtc.Count; i++)
                            {
                                DataRow newRow = dtList.NewRow();
                                newRow["selected"] = false;
                                newRow["worksheet"] = dtc[i].TableName;
                                dtList.Rows.Add(newRow);
                            }
                            PickList frmPickList = new PickList();
                            frmPickList.PickListItems = dtList;
                            frmPickList.ShowDialog();
                            for (int i = 0; i < dtList.Rows.Count; i++)
                            {
                                System.Console.WriteLine("input list={0}{1}", i, dtList.Rows[i]["selected"]);
                                if (Convert.ToBoolean(dtList.Rows[i]["selected"]) == true)
                                {
                                    nSheetNumberToUse = i;
                                }

                            }
                            DataTable dtSheetToUse = frmPickList.PickListItems;
                            for (int i = 0; i < dtSheetToUse.Rows.Count; i++)
                            {
                                System.Console.WriteLine("output list={0}{1}", i, dtSheetToUse.Rows[i]["selected"]);
                            }
                        }
                        dtInput = dtc[nSheetNumberToUse];
                        if (dtc.Count > 1)
                        {
                            DataTable dt2 = dtc[1];
                            //dt2.WriteXml("c:\\dt2-data.xml");
                            //dt2.WriteXmlSchema("c:\\dt2-schema.xml");
                            //System.Console.WriteLine("dt2.Name={0}", dt2.TableName);
                            System.Console.WriteLine("dt2.Rows.Count={0}", dt2.Rows.Count);
                            System.Console.WriteLine("dt2.Columns.Count={0}", dt2.Columns.Count);
                            for (int i = 0; i < dt2.Columns.Count; i++)
                            {
                                System.Console.WriteLine("{0}", dt2.Columns[i].ColumnName);
                                System.Console.WriteLine(" {0}", dt2.Columns[i].DataType.ToString());
                                System.Console.WriteLine(" {0}", dt2.Columns[i].MaxLength);
                            }
                            if (chkFirstRowContainsColumnNames.Checked.Equals(true) && rbtnTimecards.Checked.Equals(true))
                            {
                                for (int i = 0; i < dt2.Rows.Count; i++)
                                {
                                    if (dt2.Columns.Contains("dworkend"))
                                    {
                                        DataRow dr = dt2.Rows[i];
                                        strExcelDateTime = dr["dworkend"].ToString();
                                        nExcelDateTime = Convert.ToDouble(strExcelDateTime);
                                        strConvertedDateTime = DateTime.FromOADate(nExcelDateTime).ToString();
                                        dt2.Rows[i]["dworkend"] = strConvertedDateTime;

                                        strExcelDateTime = dr["dworkstart"].ToString();
                                        nExcelDateTime = Convert.ToDouble(strExcelDateTime);
                                        strConvertedDateTime = DateTime.FromOADate(nExcelDateTime).ToString();
                                        dt2.Rows[i]["dworkstart"] = strConvertedDateTime;

                                        System.Console.WriteLine("{0}\n", dt2.Rows[i]["dworkend"]);
                                    }
                                }
                            }
                        }
                        excelReader.Close();
                        //dtInput.WriteXml("c:\\dtInput-data.xml");
                        //dtInput.WriteXmlSchema("c:\\dtInput-schema.xml");
                        //System.Console.WriteLine("dtInput.Name={0}", dtInput.TableName);
                        //System.Console.WriteLine("dtInput.Rows.Count={0}", dtInput.Rows.Count);
                        //System.Console.WriteLine("dtInput.Columns.Count={0}", dtInput.Columns.Count);

                    }

                    for (int i = 0; i < dtInput.Columns.Count; i++)
                    {
                        System.Console.Write("{0}, ", dtInput.Columns[i].ColumnName);
                        //System.Console.WriteLine(" {0}", dtInput.Columns[i].DataType.ToString());
                        //System.Console.WriteLine(" {0}", dtInput.Columns[i].MaxLength);
                    }
                    if (dtInput.Columns.Contains("SSN"))
                    {
                        for (int i = 0; i < dtInput.Rows.Count; i++)
                        {
                            dtInput.Rows[i]["SSN"] = dtInput.Rows[i]["SSN"].ToString().Replace("-", "");
                            dtInput.AcceptChanges();
                            // if ((dtInput.Rows[i]["SSN"].ToString().Trim().Length > 0) && (dtInput.Rows[i]["SSN"].ToString().Trim().Length < 9))
                            // {
                            //     dtInput.Rows[i]["SSN"] = dtInput.Rows[i]["SSN"].ToString().Trim().PadLeft(9, '0');
                            // }
                            //System.Console.WriteLine(" {0}", dtInput.Columns[i].DataType.ToString());
                            //System.Console.WriteLine(" {0}", dtInput.Columns[i].MaxLength);
                        }
                        dtInput.AcceptChanges();
                    }
                    /*
                    for (int i = 0; i < dtInput.Rows.Count; i++)
                    {
                        int nEmptyRow = 0;
                        for (int k = 0; k < dtInput.Columns.Count; k++)
                        {
                            nEmptyRow += dtInput.Rows[i][k].ToString().Trim().Length;
                        }
                        if (nEmptyRow == 0) dtInput.Rows[i].Delete();
                    }
                    */

                    if (dtInput.Columns.Contains("SSN") && dtInput.Columns.Contains("EmployeeID"))
                    {
                        DataRow[] drWithSSN = dtInput.Select(" (SSN <> '') OR (EmployeeID <> '') ");
                        DataTable dtNew = dtInput.Clone();
                        for (int j = 0; j < drWithSSN.Length; j++)
                        {
                            // DataRow drNewRow = dtNew.NewRow();
                            // drNewRow = drWithSSN[j];
                            dtNew.ImportRow(drWithSSN[j]);
                        }
                        dtInput = dtNew.Copy();
                    }
                    else if (dtInput.Columns.Contains("SSN") && !dtInput.Columns.Contains("EmployeeID"))
                    {
                        DataRow[] drWithSSN = dtInput.Select(" (SSN <> '') ");
                        DataTable dtNew = dtInput.Clone();
                        for (int j = 0; j < drWithSSN.Length; j++)
                        {
                            // DataRow drNewRow = dtNew.NewRow();
                            // drNewRow = drWithSSN[j];
                            dtNew.ImportRow(drWithSSN[j]);
                        }
                        dtInput = dtNew.Copy();
                    }
                    else if (!dtInput.Columns.Contains("SSN") && dtInput.Columns.Contains("EmployeeID"))
                    {
                        DataRow[] drWithSSN = dtInput.Select(" (EmployeeID <> '') ");
                        DataTable dtNew = dtInput.Clone();
                        for (int j = 0; j < drWithSSN.Length; j++)
                        {
                            // DataRow drNewRow = dtNew.NewRow();
                            // drNewRow = drWithSSN[j];
                            dtNew.ImportRow(drWithSSN[j]);
                        }
                        dtInput = dtNew.Copy();
                    }
                    else
                    {
                        dtInput.Columns.Add("SSN", Type.GetType("System.String"));
                    }

                    
                    System.Console.WriteLine("\ndtInput.Rows.Count={0}", dtInput.Rows.Count);
                    if (chkFirstRowContainsColumnNames.Checked.Equals(true))
                    {
                        for (int i = 0; i < dtInput.Rows.Count; i++)
                        {
                            DataRow dr = dtInput.Rows[i];
                            if (rbtnTimecards.Checked.Equals(true))
                            {
                                if (dtInput.Columns.Contains("dworkend"))
                                {
                                    strExcelDateTime = dr["dworkend"].ToString();
                                    nExcelDateTime = Convert.ToDouble(strExcelDateTime);
                                    strConvertedDateTime = DateTime.FromOADate(nExcelDateTime).ToString();
                                    dtInput.Rows[i]["dworkend"] = strConvertedDateTime;
                                    strExcelDateTime = dr["dworkstart"].ToString();
                                    nExcelDateTime = Convert.ToDouble(strExcelDateTime);
                                    strConvertedDateTime = DateTime.FromOADate(nExcelDateTime).ToString();
                                    dtInput.Rows[i]["dworkstart"] = strConvertedDateTime;
                                    System.Console.WriteLine("{0}\n", dtInput.Rows[i]["dworkend"]);
                                }

                            }
                            else if (rbtnEmployees.Checked.Equals(true))
                            {
                                if (dtInput.Columns.Contains("birth_date"))
                                {
                                    strExcelDateTime = dr["birth_date"].ToString();
                                    if (CVenueInterface.DateVariantToDateTime(strExcelDateTime, out dtValidDate, out strConvertedDateTime))
                                        dtInput.Rows[i]["birth_date"] = strConvertedDateTime;
                                    else
                                        dtInput.Rows[i]["birth_date"] = null;
                                    /*
                                    bValidDate = DateTime.TryParse(strExcelDateTime, out dtValidDate);
                                    if (bValidDate)
                                    {
                                        dtInput.Rows[i]["birth_date"] = strExcelDateTime;
                                    }
                                    else if (strExcelDateTime.Trim().Length > 0)
                                    {
                                        nExcelDateTime = Convert.ToDouble(strExcelDateTime);
                                        strConvertedDateTime = DateTime.FromOADate(nExcelDateTime).ToString();
                                        dtInput.Rows[i]["birth_date"] = strConvertedDateTime;
                                    }
                                     */
                                }
                                /*
                                if (dtInput.Columns.Contains("hire_date"))
                                {
                                    strExcelDateTime = dr["hire_date"].ToString();

                                    if (strExcelDateTime.Trim().Length > 0)
                                    {
                                        nExcelDateTime = Convert.ToDouble(strExcelDateTime);
                                        strConvertedDateTime = DateTime.FromOADate(nExcelDateTime).ToString();
                                        dtInput.Rows[i]["hire_date"] = strConvertedDateTime;
                                    }
                                }
                                 */
                                if (dtInput.Columns.Contains("hire_date"))
                                {
                                    strExcelDateTime = dr["hire_date"].ToString();
                                    if (CVenueInterface.DateVariantToDateTime(strExcelDateTime, out dtValidDate, out strConvertedDateTime))
                                        dtInput.Rows[i]["hire_date"] = strConvertedDateTime;
                                    else
                                        dtInput.Rows[i]["hire_date"] = null;
                                }
/*
                                if (dtInput.Columns.Contains("rehire_date"))
                                {
                                    strExcelDateTime = dr["rehire_date"].ToString();
                                    if (strExcelDateTime.Trim().Length > 0)
                                    {
                                        nExcelDateTime = Convert.ToDouble(strExcelDateTime);
                                        strConvertedDateTime = DateTime.FromOADate(nExcelDateTime).ToString();
                                        dtInput.Rows[i]["rehire_date"] = strConvertedDateTime;
                                    }
                                }
 */
                                if (dtInput.Columns.Contains("rehire_date"))
                                {
                                    strExcelDateTime = dr["rehire_date"].ToString();
                                    if (CVenueInterface.DateVariantToDateTime(strExcelDateTime, out dtValidDate, out strConvertedDateTime))
                                        dtInput.Rows[i]["rehire_date"] = strConvertedDateTime;
                                    else
                                        dtInput.Rows[i]["rehire_date"] = null;
                                }



/*
                                if (dtInput.Columns.Contains("service_date"))
                                {
                                    strExcelDateTime = dr["service_date"].ToString();
                                    if (strExcelDateTime.Trim().Length > 0)
                                    {
                                        nExcelDateTime = Convert.ToDouble(strExcelDateTime);
                                        strConvertedDateTime = DateTime.FromOADate(nExcelDateTime).ToString();
                                        dtInput.Rows[i]["service_date"] = strConvertedDateTime;
                                    }
                                }
 */
                                if (dtInput.Columns.Contains("service_date"))
                                {
                                    strExcelDateTime = dr["service_date"].ToString();
                                    if (CVenueInterface.DateVariantToDateTime(strExcelDateTime, out dtValidDate, out strConvertedDateTime))
                                        dtInput.Rows[i]["service_date"] = strConvertedDateTime;
                                    else
                                        dtInput.Rows[i]["service_date"] = null;
                                }
/*
                                if (dtInput.Columns.Contains("termination_date"))
                                {
                                    strExcelDateTime = dr["termination_date"].ToString();
                                    if (strExcelDateTime.Trim().Length > 0)
                                    {
                                        nExcelDateTime = Convert.ToDouble(strExcelDateTime);
                                        strConvertedDateTime = DateTime.FromOADate(nExcelDateTime).ToString();
                                        dtInput.Rows[i]["termination_date"] = strConvertedDateTime;
                                    }
                                }
 */
                                if (dtInput.Columns.Contains("termination_date"))
                                {
                                    strExcelDateTime = dr["termination_date"].ToString();
                                    if (CVenueInterface.DateVariantToDateTime(strExcelDateTime, out dtValidDate, out strConvertedDateTime))
                                        dtInput.Rows[i]["termination_date"] = strConvertedDateTime;
                                    else
                                        dtInput.Rows[i]["termination_date"] = null;
                                }
                            }
                            else strExcelDateTime = "";
                        }
                    }
                    dtInput.AcceptChanges();
                    // dgvTransactionData.DataSource = dtInput;
                    // dgvTransactionData.Refresh();
                    if (rbtnTimecards.Checked.Equals(true))
                    {
                        dgvTransactionData.DataSource = dtInput;
                        dgvTransactionData.Refresh();
                    }
                    else if (rbtnEmployees.Checked.Equals(true))
                    {
                        dgvEmployees.DataSource = dtInput;
                        dgvEmployees.Refresh();
                    }

                    SetEnabledState(4);
                }
            }
            catch (Exception ex7)
            {
                MessageBox.Show("Excel import error: " + ex7.Message);
            }
        }

        private void button1_Click(object sender, EventArgs e)
        {
            DataTable dtFialkContracts = new DataTable();
            //if (m_ImportFile.Length == 0) 
            openFileDialog1.ShowDialog();
            if (openFileDialog1.FileName.Length == 0) return;
            tbxExcelSpreadsheetToImport.Text = openFileDialog1.FileName;
            m_ImportFile = openFileDialog1.FileName;
            cbxBatchNumber.Text = "";
            tbxJobNo.Text = "";
            tbxTransNo.Text = "";
            dgvTransactionData.DataSource = null;
            if (rbtGeneric.Checked.Equals(true))
            {
                ImportExcel(sender, e);
                return;
            };
            switch (cvi.InputFormat.Trim())
            {
                case "EMPLOYEE":
                    rbtnEmployees.Checked = true;
                    rbtnTimecards.Checked = false;
                    DataTable dtInput = new DataTable();
                    if (m_ImportFile.EndsWith(".csv", StringComparison.InvariantCultureIgnoreCase))
                    {
                        dtInput = ReadCSV(m_ImportFile, chkFirstRowContainsColumnNames.Checked);
                    }
                    else
                    {
                        ImportExcel(sender, e);
                        dtInput = CreateEmptyWorkDetailTable();
                    }
                    dgvTransactionData.DataSource = dtInput;
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    SetEnabledState(2);
                    break;
                case "LV-AEGL40-LLA":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    ImportExcel(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "LV-AEGL43-BBU":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    ImportExcel(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "LV-AEGL44-LVC":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    ImportExcel(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "LV-AEGL47-GVSB":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    ImportExcel(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "LV-AEGL50-SFR":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    ImportExcel(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "LV-AEGL50-SFW":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    ImportExcel(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "LV-AEGL54-MW":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    ImportExcel(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "LV-RIPC01-ES":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    ImportCSV(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "LV-RIPC01-SM":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    ImportCSV(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "WB-WARN23-AC":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    ImportCSV(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "WB-WARN23-OA":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    ImportCSV(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "LV-BARF01":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    ImportExcel(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "MU-{TOUR}":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    ImportExcel(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "MU-{TOUR}-Horizonal":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    ImportExcel(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "MU-{STAFF}":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    ImportExcel(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "MM-CSV-01":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    if (m_ImportFile.EndsWith(".xlsx"))
                        ImportExcel(sender, e);
                    else if (m_ImportFile.EndsWith(".xls"))
                        ImportExcel(sender, e);
                    else if (m_ImportFile.EndsWith(".xml"))
                        ImportExcel(sender, e);
                    else
                        ImportCSV(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "BLUEPRINT":
                    rbtnEmployees.Checked = false;
                    rbtnTimecards.Checked = true;
                    if (m_ImportFile.EndsWith(".xlsx"))
                        ImportExcel(sender, e);
                    else if (m_ImportFile.EndsWith(".xls"))
                        ImportExcel(sender, e);
                    else if (m_ImportFile.EndsWith(".xlsm"))
                        ImportExcel(sender, e);
                    else if (m_ImportFile.EndsWith(".xml"))
                        ImportExcel(sender, e);
                    else
                        ImportCSV(sender, e);
                    // cvi.CreateTimecardUpload_Blueprint(sender, e);
                    cbxBatchNumber.Text = "";
                    this.Text = "";
                    break;
                case "FIALK":
                    dtFialkContracts = cvi.GetBarryFialkContractTypes();
                    break;
                default:
                    if (
                        (
                        cmbInputFormat.Text.Trim().Equals("Warner Brothers -> Angel City (WARN23)", StringComparison.InvariantCultureIgnoreCase)
                        ||
                        cmbInputFormat.Text.Trim().Equals("Warner Brothers -> On-Air (WARN23)", StringComparison.InvariantCultureIgnoreCase)
                        ||
                        cmbInputFormat.Text.Trim().Equals("Warner Brothers (Angel City)", StringComparison.InvariantCultureIgnoreCase)
                        ||
                        cmbInputFormat.Text.Trim().Equals("Warner Brothers (On-Air)", StringComparison.InvariantCultureIgnoreCase)
                        ))
                    {
                        rbtnEmployees.Checked = false;
                        rbtnTimecards.Checked = true;
                        ImportCSV(sender, e);
                        cbxBatchNumber.Text = "";
                        this.Text = "";
                    }
                    else if (cmbInputFormat.Text.Trim().Equals("Live Venue - AEG Live LA"))
                    {
                        rbtnEmployees.Checked = false;
                        rbtnTimecards.Checked = true;
                        ImportExcel(sender, e);
                        cbxBatchNumber.Text = "";
                        this.Text = "";
                    }
                    else if (tbxExcelSpreadsheetToImport.Text.EndsWith(".001", StringComparison.InvariantCultureIgnoreCase))
                    {
                        rbtnEmployees.Checked = false;
                        rbtnTimecards.Checked = true;
                        ImportCSV(sender, e);
                        cbxBatchNumber.Text = "";
                        this.Text = "";
                    }
                    else if (tbxExcelSpreadsheetToImport.Text.EndsWith(".003", StringComparison.InvariantCultureIgnoreCase))
                    {
                        rbtnEmployees.Checked = false;
                        rbtnTimecards.Checked = true;
                        ImportRoseQuarterStagehandsCSVTimecards(sender, e);
                        cbxBatchNumber.Text = "";
                        this.Text = "";
                    }
                    else if (tbxExcelSpreadsheetToImport.Text.EndsWith(".txt", StringComparison.InvariantCultureIgnoreCase))
                    {
                        ImportCSV(sender, e);
                        cbxBatchNumber.Text = "";
                        this.Text = "";
                    }
                    else if (tbxExcelSpreadsheetToImport.Text.EndsWith(".csv", StringComparison.InvariantCultureIgnoreCase))
                    {
                        rbtnTimecards.Checked = true;
                        rbtnEmployees.Checked = true;
                        ImportCSV(sender, e);
                        cbxBatchNumber.Text = "";
                        this.Text = "";
                    }
                    else if (tbxExcelSpreadsheetToImport.Text.EndsWith(".xls", StringComparison.InvariantCultureIgnoreCase))
                    {
                        ImportExcel(sender, e);
                        cbxBatchNumber.Text = "";
                        this.Text = "";
                        
                    }
                    else if (tbxExcelSpreadsheetToImport.Text.EndsWith(".xlsx", StringComparison.InvariantCultureIgnoreCase))
                    {
                        ImportExcel(sender, e);
                        cbxBatchNumber.Text = "";
                        this.Text = "";
                    }
                    break;
            }
           
        }

        private void lblSpreadsheetToImport_Click(object sender, EventArgs e)
        {

            openFileDialog1.ShowDialog();
            m_ImportFile = openFileDialog1.FileName;
            tbxExcelSpreadsheetToImport.Text = m_ImportFile;
        }

        private void frmManualInterface_Load(object sender, EventArgs e)
        {
#if SEND_EMAIL
                System.Net.Mail.MailMessage message = new System.Net.Mail.MailMessage();
                message.To.Add("dbilka@capspayroll.com");
                message.Subject = "AEG Interface";
                message.From = new System.Net.Mail.MailAddress("dbilka@capsuniversalpayroll.com");
                message.Body = "Testing";

                System.Net.Mail.SmtpClient smtp = new System.Net.Mail.SmtpClient("coloeml64.capsop.local");
                smtp.Credentials = new System.Net.NetworkCredential("dbilka", "password");
                smtp.Send(message);
#endif
            btnTestDataTable.Enabled = false;
            btnTestDataTable.Visible = false;
            btnLocalTaxFile.Enabled = false;
            btnLocalTaxFile.Visible = false;
            btnUploadGLTransactions.Enabled = true;
            btnUploadGLTransactions.Visible = true;
            button1.Enabled = false;
            button1.Visible = false;
            button2.Enabled = false;
            button2.Visible = false;
            btnCreateT4AXMLFiles.Enabled = true;
            btnCreateT4AXMLFiles.Visible = true;
            btnUploadToDatabase.Enabled = false;
            btnUploadToDatabase.Visible = false;
            dtWorkStart.Visible = false;
            dtWorkStart.Enabled = false;
            chkDebugMode.Enabled = false;
            chkDebugMode.Visible = false;
            openFileDialog1.FileName = "";
            m_HeightOffset = this.Height - dgvTransactionData.Height;
            m_WidthOffset = this.Width - dgvTransactionData.Width;
            // 2015-06-08
            // this.cmbInputFormat.Items.Add("Coachella CSV");
            //            this.cmbInputFormat.Items.Add("Coachella Excel");
            // this.cmbInputFormat.Items.Add("Live Venue - AEG Live LA");
            //this.cmbInputFormat.Items.Add("RoseQuarter (Event Staff)");
           // this.cmbInputFormat.Items.Add("RoseQuarter (Stagehands)");
           // this.cmbInputFormat.Items.Add("Warner Brothers (Angel City)");
           // this.cmbInputFormat.Items.Add("Warner Brothers (On-Air)");


            //            this.cmbInputFormat.Items.Add("MasterMind");
            //this.cmbInputFormat.Items.Add("XML");
            openFileDialog1.Filter = "Timecards (*.001)|*.001|Timecards (*.002)|*.002|Timecards (*.003)|*.003|Employee Data (*.csv)|*.csv|Excel Worksheets (*.xls)|*.xls|Excel 2007 Worksheets (*.xlsx)|*.xlsx|XML (*.xml)|*.xml|All Files (*.*)|*.*";
            CAPSCSVInterface.Properties.Settings app = new CAPSCSVInterface.Properties.Settings();
            if (app.CreateEmployeeMasterFileUploadFromTimecard.Equals(true))
                chkCreateEmployeeMasterFileUploadFromTimecard.Checked = true;
            else
                chkCreateEmployeeMasterFileUploadFromTimecard.Checked = false;
            DataTable dtList = new DataTable();
            dtList.Columns.Add("name");
            dtList.Columns.Add("server");
            this.toolStripStatusLabel1.Text = app.Version;
            string[] strServers = app.ServerList.Split(' ');
            Object[] objDefault = { app.DefaultServer, app.DefaultServer };
            dtList.Rows.Add(objDefault);
            Object[] objRow = { "", "" };
            for (int i = 0; i < strServers.Length; i++)
            {
                objRow[0] = strServers[i];
                objRow[1] = strServers[i];
                dtList.Rows.Add(objRow);
            }

            //            Object[] objDev  = {app.};
            //          Object[] objTest = {"colosqltest", "colosqltest"};
            //       Object[] objLax  = {"colosql64", "colosql64"};
            //       Object[] objDB   = {"colodb", "colodb"};
            //       Object[] objChi = { "chisql64", "chisql64" };
            //            dtList.Rows.Add(objNull);
            //     dtList.Rows.Add(objDev);
            //     dtList.Rows.Add(objTest);
            //     dtList.Rows.Add(objLax);
            //     dtList.Rows.Add(objDB);
            //     dtList.Rows.Add(objChi);
            //            DataTable dtList = SmoApplication.EnumAvailableSqlServers();
            //            for (int i = 0; i < dtList.Columns.Count; i++)
            //                System.Console.Write("{0}\n", dtList.Columns[i].ColumnName);
            cmbReadServerList.Text = app.ReadServer;
//            cmbReadServerList.DataSource = dtList;
//            cmbReadServerList.DisplayMember = "name";
//            cmbReadServerList.ValueMember = "server";
            if (app.LockedDatabase == true) cmbReadDatabase.Enabled = false;
            if (app.LockedServer == true) cmbReadServerList.Enabled = false;
            // cmbCPServerList.Items.Add("colomysql-gtnprod");
            // cmbCPServerList.Text = "colomysql-gtnprod";
            // cmbCPDatabaseList.Items.Add("caps_pay_payroll_r15");
            // cmbCPDatabaseList.Items.Add("caps_pay_payroll_r10");
            // cmbCPDatabaseList.Items.Add("caps_pay_payroll_r13");
            // cmbCPDatabaseList.Items.Add("caps_pay_payroll_r14");

            // cmbWriteDatabase.Text = "caps_pay_payroll_r15_STG2";
            cmbWriteDatabase.Text = "caps_pay_payroll_PROD";
            cmbInputFormat.Visible = true;
            lblInputFormat.Visible = true;
            tbxWorkZipCode.Visible = false;
            lblWorkZipCode.Visible = false;
            tbxWorkCity.Visible = false;
            lblWorkCity.Visible = false;
            tbxWorkState.Visible = false;
            lblWorkState.Visible = false;
            tbxJobNo.Visible = false;
            lblJobNumber.Visible = false;
            tbxTransNo.Visible = false;
            lblTransNumber.Visible = false;
            lblCompany.Visible = false;

            btnCreateT4AXMLFiles.Visible = false;
            btnUploadGLTransactions.Visible = false;
            btnPittsburgh.Visible = false;
            btnUploadGLTransactions.Visible = false;
            btnImportEmployeeList.Visible = false;
            btnDomainMembership.Visible = false;
            btnDomainMembership.Enabled = false;
            cmdCustomerProductionNumbers.Visible = false;
            cmdCustomerProductionNumbers.Enabled = false;
            btnUploadGLTransactions.Visible = false;
            btnUploadGLTransactions.Enabled = false;
            SetEnabledState(1);

            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            LoadInterfaceUploadSettings();
            GetCompanyList();
            dtIncomingInterfaceList = cvi.GetIncomingInterfaceFormatsAvailableList();
            dgvIncomingInterfaceFormats.DataSource = dtIncomingInterfaceList;

            this.cmbInputFormat.DataSource = dtIncomingInterfaceList;
            this.cmbInputFormat.DisplayMember = "description";
            this.cmbInputFormat.ValueMember = "idIncoming_interface";
            this.cmbInputFormat.DropDownWidth = this.ComboBoxDropDownWidth(cmbInputFormat);
            this.cmbInputFormat.SelectedIndex = 0;
            //            if (Environment.UserName.Contains("dbilka"))
            //            {
            //                btnValidateTheJobTransaction.Enabled = true;
            //                btnValidateTheJobTransaction.Visible = true;
            //            }
            //            else
            //            {
            //                btnValidateTheJobTransaction.Enabled = false;
            //                btnValidateTheJobTransaction.Visible = false;
            //            }
            cmbWriteServerList.SelectedIndex = cmbWriteServerList.FindStringExact(appSettings.DefaultServer);
            /*
            for (int i = 0; i < cmbWriteServerList.Items.Count; i++)
            {
                
                cmbWriteServerList.SelectedIndex = i;
                System.Console.WriteLine("{0}\n", cmbWriteServerList.SelectedValue);
                System.Console.WriteLine("{0}\n", cmbWriteServerList.SelectedItem);
                if (cmbWriteServerList.Text.ToString().Equals(appSettings.DefaultServer))
                {
                    break;
                }
            }
             */
            /*
            for (int i = 0; i < cmbReadServerList.Items.Count; i++)
            {
                cmbReadServerList.SelectedIndex = i;
                System.Console.WriteLine("{0}\n", cmbReadServerList.SelectedValue);
                if (cmbReadServerList.Items[i].ToString().Equals(appSettings.DefaultServer))
                {
                    break;
                }
            }
            */
            cmbReadServerList.SelectedIndex = cmbReadServerList.FindStringExact(appSettings.DefaultServer);
            cmbWriteServerList_SelectedValueChanged(sender, e);
            cmbReadServerList_SelectedValueChanged(sender, e);
        }

        private void frmManualInterface_Resize(object sender, EventArgs e)
        {
            dgvTransactionData.Height = this.Height - m_HeightOffset;
            dgvTransactionData.Width = this.Width - m_WidthOffset;
        }

        private void btnUploadToDatabase_Click(object sender, EventArgs e)
        {
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection con = new System.Data.SqlClient.SqlConnection();
            con.ConnectionString = appSettings.conDBServer.Replace("{0}", cmbReadServerList.Text.ToString().Trim()).Replace("{1}", cmbReadDatabase.SelectedValue.ToString().Trim());

            for (int i = 0; i < dtInput.Columns.Count; i++)
            {
                System.Console.WriteLine("c{0}, Type={1}, Name={2}\n", i, dtInput.Columns[i].DataType.Name.ToString(), dtInput.Columns[i].ColumnName);
            }



            con.Open();
            if (con.State == ConnectionState.Open)
            {
                string strSQL = "";
                if (rbtGeneric.Checked.Equals(true))
                {
                    strSQL = "CREATE TABLE [##spreadsheet] ([cjobno] [char](10) NULL, [ctransno] [char](10) NULL, [cinvno_derived] [char](10) NULL, [cinvno] [char](10) NULL, [dinvoice] [datetime] NULL, [description] [varchar] (max) NULL,  [episode] [char](10) NULL, [id] [int] IDENTITY(1,1) NOT NULL, CONSTRAINT [PK_spreadsheet_id] PRIMARY KEY CLUSTERED ([id] ASC));";
                }
                else if (rbtnTimecards.Checked.Equals(true))
                {
                    // was coachella timecards
                    // strSQL = "CREATE TABLE [##timecards] ([cempno] [char](10) NULL, [cperftype] [char](20) NULL, [cpaytype] [char](20) NULL, [nunits] [numeric](16, 4) NULL, [nrate] [numeric](16, 4) NULL, [nscale] [numeric](16, 4) NULL, [dworkstart] [datetime] NULL, [dworkend] [datetime] NULL, [cunionno] [char](10) NOT NULL DEFAULT (''), [cconttype] [char](20) NOT NULL DEFAULT (''), [ccontno] [char](15) NOT NULL DEFAULT (''), [cwccode] [char](10) NOT NULL DEFAULT (''), [ccostcode] [char](20) NOT NULL DEFAULT (''), [cpayperiod] [char](2) NOT NULL DEFAULT (''), [id] [int] IDENTITY(1,1) NOT NULL, CONSTRAINT [PK_timecards_id] PRIMARY KEY CLUSTERED ([id] ASC));";
                    strSQL = "CREATE TABLE [##timecards] ([cempno] [char](10) NOT NULL DEFAULT (''), [cworkdiv] [char](20) NULL DEFAULT(''), [cdept] [char](20) NULL  DEFAULT(''), [cprojectgl] [char](20) NULL  DEFAULT(''), [cjobgl] [char](20) NULL  DEFAULT(''), [dworkstart] [datetime], [dworkend] [datetime], [nunits] [numeric](16, 4) NULL DEFAULT (0), cearn_code char(10) default (''), nrate [numeric](16, 4) default (0), cdedcode char(10) default(''), cunionno char(10) default (''), cconttype char(10) default (''), [cperftype] char(10) NULL DEFAULT(''), [cwccode] char(10) NULL DEFAULT(''), [cdeptno] char(3) NULL DEFAULT('CR'), [cpayperiod] char(2) NULL  DEFAULT('BW'), [nscale] [numeric](16, 4) NULL DEFAULT (1), [cengageid] [char](12) NOT NULL DEFAULT (''), [id] [int] IDENTITY(1,1) NOT NULL, CONSTRAINT [PK_timecards_id] PRIMARY KEY CLUSTERED ([id] ASC));";
                    strSQL = "CREATE TABLE [##timecards] ([cempno] [char](10) NOT NULL DEFAULT (''), [cworkdiv] [char](20) NULL DEFAULT(''), [cdept] [char](20) NULL  DEFAULT(''), [cprojectgl] [char](20) NULL  DEFAULT(''), [cjobgl] [char](20) NULL  DEFAULT(''), [dworkstart] [datetime], [dworkend] [datetime], [nunits] [numeric](16, 4) NULL DEFAULT (0), cearn_code char(10) default (''), nrate [numeric](16, 4) default (0), cdedcode char(10) default(''), cunionno char(10) default (''), cconttype char(10) default (''), [cperftype] char(10) NULL DEFAULT(''), [cwccode] char(10) NULL DEFAULT(''), [cdeptno] char(3) NULL DEFAULT('CR'), [cpayperiod] char(2) NULL  DEFAULT('BW'), [nscale] [numeric](16, 4) NULL DEFAULT (1), [cengageid] [char](12) NOT NULL DEFAULT (''))";
                    strSQL = "CREATE TABLE [##timecards] ([cempno] [char](10) NOT NULL DEFAULT (''), [cworkdiv] [char](20) NULL DEFAULT(''), [cdept] [char](20) NULL  DEFAULT(''), [cprojectgl] [char](20) NULL  DEFAULT(''), [cjobgl] [char](20) NULL  DEFAULT(''), [dworkstart] [char] (20), [dworkend] [char] (20), [nunits] [char](20) NULL DEFAULT (''), cearn_code char(10) default (''), nrate [char](20) default (0), cdedcode char(10) default(''), cunionno char(10) default (''), cconttype char(10) default (''), [cperftype] char(10) NULL DEFAULT(''), [cwccode] char(10) NULL DEFAULT(''), [cdeptno] char(3) NULL DEFAULT('CR'), [cpayperiod] char(2) NULL  DEFAULT('BW'), [nscale] [char](20) NULL DEFAULT (''), [cengageid] [char](12) NOT NULL DEFAULT (''))";
                }
                else if (rbtnEmployees.Checked.Equals(true))
                {
                    strSQL = "CREATE TABLE [##employees] ([cssn] [char](10) NULL, [cfname] [char](20), [clname] [char] (20), [cinitial] [char] (2), [caddr1] char(40), [caddr2] char(40), [ccity] char(20), [cstate] [char] (2), [czip] char(10), [cphone] [char](20) NULL, [csex] char(10), [cethniccd] char(10), ceeoid char(10), dbirth datetime, dhire datetime, dservice datetime, dterminate datetime, drehired datetime, chomevenue char(10), cdeptno char(10), cpaytype char(2), cpayperiod char(2), cunionno char(10), ctaxstate char(2), csutastate char(2), crehireeli char(10), [i9_exp_date] datetime, [ctermreas] char(10),  [ctermstat] char(10), [nbpayrate] numeric(16,4), cwccode char(10), chomediv char(10), chomedept char(10), cperftype char(10), [id] [int] IDENTITY(1,1) NOT NULL CONSTRAINT [PK_employees_id] PRIMARY KEY CLUSTERED ([id] ASC));";
                }
                System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = con;
                cmd.CommandType = CommandType.Text;
                cmd.CommandText = strSQL;
                try
                {
                    int nResult = cmd.ExecuteNonQuery();
                    System.Data.SqlClient.SqlBulkCopy sbcOutput = new System.Data.SqlClient.SqlBulkCopy(con);
                    if (rbtnTimecards.Checked.Equals(true))
                        sbcOutput.DestinationTableName = "[##timecards]";
                    else if (rbtGeneric.Checked.Equals(true))
                        sbcOutput.DestinationTableName = "[##spreadsheet]";
                    else
                        sbcOutput.DestinationTableName = "[##employees]";
                    sbcOutput.WriteToServer(dtInput);
                    if (rbtnTimecards.Checked.Equals(true) && (!false))
                    {
                        /* COACHELLA
                        cmd.CommandText = "ALTER TABLE ##timecards ADD cjobno CHAR(10), ctransno CHAR(10), cemptrno CHAR(10), [cusetype] [char](20) NULL, [lrateovr] [smallint] NULL DEFAULT (0), [lguarantee] [smallint] NULL DEFAULT (0), [cagentno] [char](10) NULL, [ncommrate] [numeric](16, 4) NULL, [lcommovr] [smallint] NULL DEFAULT (0), [lpayagent] [smallint] NULL DEFAULT (0), [lddctses] [smallint] NULL DEFAULT (0), [lddctptod] [smallint] NULL DEFAULT (0), [crevacct] [char](30) NULL, [cexpacct] [char](30) NULL, [mnotes] [text] NULL, [dwork] [datetime] NULL, [lsession] [smallint] NOT NULL DEFAULT (0), [npaid] [numeric](16, 2) NULL DEFAULT (0), [ctcno] [char](10) NULL, [ctrsno] [char](10) NULL, [lprpost] [smallint] NULL DEFAULT (0), [lprappl] [smallint] NULL DEFAULT (0), [nusecycle] [int] NOT NULL DEFAULT (0), [nrateadj] [numeric](16, 4) NULL DEFAULT (0), [nwcamt] [numeric](16, 4) NOT NULL DEFAULT (0), [npenunits] [numeric](16, 4) NOT NULL DEFAULT (0), [lpenover] [smallint] NOT NULL DEFAULT (0), [nwcunits] [numeric](16, 4) NOT NULL DEFAULT (0), [lwcover] [smallint] NOT NULL DEFAULT (0), [nextrate] [numeric](16, 4) NOT NULL DEFAULT (0), [cprgrpid] [char](15) NOT NULL DEFAULT (''), [npenamt] [numeric](16, 2) NOT NULL DEFAULT (0), [ccustno] [char](10) NOT NULL DEFAULT (''), [cinvno] [char](10) NOT NULL DEFAULT (''), [ncontrate] [numeric](16, 2) NOT NULL DEFAULT (0), [cdeptno] [char](10) NOT NULL DEFAULT (''), [lreversed] [smallint] NOT NULL DEFAULT (0), [cvouchno] [char](20) NOT NULL DEFAULT (''), [ccustprdno] [char](20) NOT NULL DEFAULT (''), [cresstate] [char](2) NOT NULL DEFAULT ('')";
                        cmd.ExecuteNonQuery();
                        * */
                        cmd.CommandText = "EXEC [webdb].[renumber_emp_trans] '" + tbxJobNo.Text.Trim() + "', '" + tbxTransNo.Text.Trim() + "'";
                        System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                        dtOutput = new DataTable();
                        dtOutput.Load(reader);
                        frmResults frm = new frmResults();
                        frm.dtResults = dtOutput;
                        frm.Show();
                        sbcOutput.DestinationTableName = "tjemptrans";
                        // sbcOutput.WriteToServer(dtOutput);
                    }
                }
                catch (Exception exUpload)
                {
                    System.Console.WriteLine("Error in uploading to database:\nSource: {0} \nMessage: {0}", exUpload.Source, exUpload.Message);
                }
                finally
                {
                    con.Close();
                }
            }
            else System.Console.WriteLine("Unable to open a connection to the server: {0}", con.ConnectionString);
        }

        private void btnCSVImport_Click(object sender, EventArgs e)
        {
            ImportCSV(sender, e);
        }

        private void tbxExcelSpreadsheetToImport_Leave(object sender, EventArgs e)
        {
            m_ImportFile = tbxExcelSpreadsheetToImport.Text.Trim();
        }

        private string GetDataType(System.Data.DataColumn dc)
        {
            return "";
        }

        private void btnTestDataTable_Click(object sender, EventArgs e)
        {
            CPrinting cPrint = new CPrinting();
            cPrint.ListPrinters();
            System.Console.WriteLine("CREATE TABLE [{0}] (", dtInput.TableName);
            for (int i = 0; i < dtInput.Columns.Count; i++)
            {
                System.Console.Write("{0} {1} {2}", dtInput.Columns[i].ColumnName.ToString(), dtInput.Columns[i].ToString(), dtInput.Columns[i].MaxLength);
                if ((i + 1) < dtInput.Columns.Count) System.Console.Write(", ");
            }
            System.Console.WriteLine(");");
        }

        private void tbxExcelSpreadsheetToImport_TextChanged(object sender, EventArgs e)
        {

        }


        private void UploadEmployees(object sender, EventArgs e)
        {
            int nYear;
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection con = new System.Data.SqlClient.SqlConnection();
            con.ConnectionString = appSettings.conDBServer.Replace("{0}", cmbReadServerList.Text.ToString().Trim()).Replace("{1}", cmbReadDatabase.SelectedValue.ToString().Trim()); ;
            string strSBatch = "dbo.tj_interface_upload_add_batch";
            string strSProc = "dbo.tj_interface_add_employee";

            string strUserId = Environment.UserName;
            string strDomainName = Environment.UserDomainName;
            string strMachineName = Environment.MachineName;
            try
            {

                con.Open();
                if (con.State == ConnectionState.Open)
                {
                    System.Data.SqlClient.SqlCommand cmdBatch = new System.Data.SqlClient.SqlCommand();
                    cmdBatch.Connection = con;
                    cmdBatch.CommandType = CommandType.StoredProcedure;
                    cmdBatch.CommandText = strSBatch;
                    cmdBatch.Parameters.Add("@cinterfaceid", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                    cmdBatch.Parameters.Add("@cfilename", SqlDbType.VarChar).Direction = ParameterDirection.Input;
                    cmdBatch.Parameters.Add("@cjobno", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                    cmdBatch.Parameters.Add("@ctransno", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                    cmdBatch.Parameters.Add("@cremarks", SqlDbType.VarChar).Direction = ParameterDirection.Input;
                    cmdBatch.Parameters.Add("@nbatchid", SqlDbType.Int).Direction = ParameterDirection.Output;

                    cmdBatch.Parameters["@cinterfaceid"].Value = "CAPSImport";
                    cmdBatch.Parameters["@cfilename"].Value = m_ImportFile;
                    cmdBatch.Parameters["@cjobno"].Value = tbxJobNo.Text.Trim();
                    cmdBatch.Parameters["@ctransno"].Value = tbxTransNo.Text.Trim();
                    cmdBatch.Parameters["@cremarks"].Value = "";
                    cmdBatch.ExecuteNonQuery();
                    int nBatchId = Convert.ToInt32(cmdBatch.Parameters["@nbatchid"].Value.ToString());
                    System.Console.Write("Batch #{0}\n", nBatchId);
                    cbxBatchNumber.Text = nBatchId.ToString().Trim();

                    System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                    cmd.Connection = con;
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.CommandText = strSProc;
                    cmd.Parameters.Add("@cempno", SqlDbType.Char, 11).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@cfname", SqlDbType.Char, 20).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@clname", SqlDbType.Char, 20).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@cinitial", SqlDbType.Char, 2).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@caddr1", SqlDbType.Char, 40).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@caddr2", SqlDbType.Char, 40).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@ccity", SqlDbType.Char, 20).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@cstate", SqlDbType.Char, 2).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@czip", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@cphone", SqlDbType.Char, 20).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@csex", SqlDbType.Char, 1).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@ceeoid", SqlDbType.Char, 1).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@cethniccd", SqlDbType.Char, 1).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@dbirth", SqlDbType.DateTime).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@dhire", SqlDbType.DateTime).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@drehired", SqlDbType.DateTime).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@dservice", SqlDbType.DateTime).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@dterminate", SqlDbType.DateTime).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@chomevenue", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@cdeptno", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@cpaytype", SqlDbType.Char, 2).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@cpayperiod", SqlDbType.Char, 2).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@cunionno", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@ctaxstate", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@csutastate", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@crehireeli", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@dexpirei9", SqlDbType.DateTime).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@ctermreas", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@ctermstat", SqlDbType.Char, 1).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@napayrate", SqlDbType.Decimal).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@cwccode", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@chomediv", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@chomedept", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@cperftype", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                    cmd.Parameters.Add("@nbatchid", SqlDbType.Int).Direction = ParameterDirection.Input;

                    for (int i = 0; i < dtInput.Columns.Count; i++)
                    {
                        System.Console.WriteLine("c{0}, Type={1}, Name={2}\n", i, dtInput.Columns[i].DataType.Name.ToString(), dtInput.Columns[i].ColumnName);
                    }
                    for (int i = 0; i < dtInput.Rows.Count; i++)
                    { //SSN,DIV,DEPT,PROJECT,JOB,DWORKSTART,DWORKEND,NUNITS,EARN_CODE,NRATE,DED_CODE,CUNIONNO,CONTTYPE,
                        // CPERFTYPE,CWCCODE,CDEPTNO,CPAYPERIOD,NSCALE,ENGAGEMENT
                        cmd.Parameters["@cempno"].Value = dtInput.Rows[i][0].ToString();
                        cmd.Parameters["@cfname"].Value = dtInput.Rows[i][1].ToString();
                        cmd.Parameters["@clname"].Value = dtInput.Rows[i][2].ToString();
                        cmd.Parameters["@cinitial"].Value = dtInput.Rows[i][3].ToString();
                        cmd.Parameters["@caddr1"].Value = dtInput.Rows[i][4].ToString();
                        cmd.Parameters["@caddr2"].Value = dtInput.Rows[i][5].ToString();
                        cmd.Parameters["@ccity"].Value = dtInput.Rows[i][6].ToString();
                        cmd.Parameters["@cstate"].Value = dtInput.Rows[i][7].ToString();
                        cmd.Parameters["@czip"].Value = dtInput.Rows[i][8].ToString();
                        cmd.Parameters["@cphone"].Value = dtInput.Rows[i][9].ToString();
                        cmd.Parameters["@csex"].Value = dtInput.Rows[i][10].ToString();
                        cmd.Parameters["@cethniccd"].Value = dtInput.Rows[i][11].ToString();
                        cmd.Parameters["@ceeoid"].Value = dtInput.Rows[i][12].ToString();

                        if (dtInput.Rows[i][13] == null) cmd.Parameters["@dbirth"].Value = null;
                        else if (dtInput.Rows[i][13].ToString().Trim().Length == 0) cmd.Parameters["@dbirth"].Value = null;
                        else
                        {
                            try
                            {
                                nYear = Convert.ToDateTime(dtInput.Rows[i][13].ToString()).Year;
                            }
                            catch (Exception exInner)
                            {
                                nYear = -1;
                            }
                            if (nYear < 1800)
                            {
                                cmd.Parameters["@dbirth"].Value = "1799-12-31 23:59:59";
                            }
                            else cmd.Parameters["@dbirth"].Value = dtInput.Rows[i][13].ToString();
                        }
                        if (dtInput.Rows[i][14] == null) cmd.Parameters["@dhire"].Value = null;
                        else if (dtInput.Rows[i][14].ToString().Trim().Length == 0) cmd.Parameters["@dhire"].Value = null;
                        else cmd.Parameters["@dhire"].Value = dtInput.Rows[i][14].ToString();



                        if (dtInput.Rows[i][15] == null) cmd.Parameters["@drehired"].Value = null;
                        else if (dtInput.Rows[i][15].ToString().Trim().Length == 0) cmd.Parameters["@drehired"].Value = null;
                        else cmd.Parameters["@drehired"].Value = dtInput.Rows[i][15].ToString();

                        if (dtInput.Rows[i][16] == null) cmd.Parameters["@dservice"].Value = null;
                        else if (dtInput.Rows[i][16].ToString().Trim().Length == 0) cmd.Parameters["@dservice"].Value = null;
                        else cmd.Parameters["@dservice"].Value = dtInput.Rows[i][16].ToString();


                        if (dtInput.Rows[i][17] == null) cmd.Parameters["@dterminate"].Value = null;
                        else if (dtInput.Rows[i][17].ToString().Trim().Length == 0) cmd.Parameters["@dterminate"].Value = null;
                        else cmd.Parameters["@dterminate"].Value = dtInput.Rows[i][17].ToString();

                        cmd.Parameters["@chomevenue"].Value = dtInput.Rows[i][18].ToString();
                        cmd.Parameters["@cdeptno"].Value = dtInput.Rows[i][19].ToString();
                        cmd.Parameters["@cpaytype"].Value = dtInput.Rows[i][20].ToString();
                        cmd.Parameters["@cpayperiod"].Value = dtInput.Rows[i][21].ToString();
                        cmd.Parameters["@cunionno"].Value = dtInput.Rows[i][22].ToString();
                        cmd.Parameters["@ctaxstate"].Value = dtInput.Rows[i][23].ToString();
                        cmd.Parameters["@csutastate"].Value = dtInput.Rows[i][24].ToString();
                        cmd.Parameters["@crehireeli"].Value = dtInput.Rows[i][25].ToString();

                        if (dtInput.Rows[i][26] == null) cmd.Parameters["@dexpirei9"].Value = null;
                        else if (dtInput.Rows[i][26].ToString().Trim().Length == 0) cmd.Parameters["@dexpirei9"].Value = null;
                        else cmd.Parameters["@dexpirei9"].Value = dtInput.Rows[i][26].ToString();

                        cmd.Parameters["@ctermreas"].Value = dtInput.Rows[i][27].ToString();
                        cmd.Parameters["@ctermstat"].Value = dtInput.Rows[i][28].ToString();
                        if (dtInput.Rows[i][29].ToString().Length == 0)
                            cmd.Parameters["@napayrate"].Value = 5.15;
                        else cmd.Parameters["@napayrate"].Value = dtInput.Rows[i][29].ToString();
                        cmd.Parameters["@cwccode"].Value = dtInput.Rows[i][30].ToString();
                        cmd.Parameters["@chomediv"].Value = dtInput.Rows[i][31].ToString();
                        cmd.Parameters["@chomedept"].Value = dtInput.Rows[i][32].ToString();
                        cmd.Parameters["@cperftype"].Value = dtInput.Rows[i][33].ToString();
                        cmd.Parameters["@nbatchid"].Value = nBatchId;
                        cmd.ExecuteNonQuery();
                    }
                    con.Close();
                    SetEnabledState(3);
                }
            }
            catch (Exception ex1)
            {
                MessageBox.Show("Error while processing employees : " + ex1.Message);

            }
        }

        private void btnValidateImportFile_Click(object sender, EventArgs e)
        {

            if (dtInput.Columns.Contains("EmployeeID"))
            {
                for (int i = 0; i < dtInput.Rows.Count; i++)
                {
                    if (dtInput.Rows[i]["EmployeeID"].ToString().Trim().Length > 0)
                    {
                        dtInput.Rows[i]["SSN"] = cvi.GetEmployee(cvi.idEor, dtInput.Rows[i]["SSN"].ToString(), dtInput.Rows[i]["EmployeeID"].ToString().Trim());
                    }
                }
                dtInput.AcceptChanges();
            }

            if (cmbInputFormat.SelectedIndex > -1)
            {
                cvi.InputFormat = dtIncomingInterfaceList.Rows[cmbInputFormat.SelectedIndex]["idIncoming_interface"].ToString();
            }

            if (cvi.ClientId.Equals(""))
            {
                CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
                cvi.ReadDatabase = this.GetDatabase(cmbReadServerList.Text);
                cvi.ReadServer = this.GetDatabaseServer(this.cmbReadServerList.Text);
                cvi.ReadUserId = appSettings.ReadUserId;
                cvi.ReadPassword = appSettings.ReadPassword;
                DataGridViewSelectedRowCollection rows = this.dgvContractList.SelectedRows;
                if (rows.Count > 0)
                {
                    DataTable dtTest = (DataTable) this.dgvContractList.DataSource;
                    if (dtTest.Columns.Contains("idClient"))
                        ClientId = rows[0].Cells["idClient"].Value.ToString();
                    else
                        ClientId = rows[0].Cells["Client_Id"].Value.ToString();

                    if (dtTest.Columns.Contains("idProject"))
                        ProjectId = rows[0].Cells["idProject"].Value.ToString();
                    else
                        ProjectId = rows[0].Cells["Project_Id"].Value.ToString();

                    cvi.ClientId = ClientId;
                    cvi.ProjectId = ProjectId;
                }
            }

            int iTimeCardRows = ((DataTable)dgvTransactionData.DataSource).Rows.Count;
 /*
            if (iTimeCardRows <= 0) return;
            else if (iTimeCardRows == 1)
            {
                if (((DataTable)dgvTransactionData.DataSource).Rows[0]["SSN"].ToString().Trim().Length == 0)
                {
                    return;
                }

            }
 */
            this.Text = "starting validation...";

            if (cvi.InputFormat.Equals("BLUEPRINT"))
            {
                DataTable dtIn = (DataTable)dgvTransactionData.DataSource;
                for (int i = 0; i < dtIn.Rows.Count; i++)
                {
                    String x_Staff_ID = dtIn.Rows[i]["x_Staff_ID"].ToString().Trim();
                    double Staff_ID = 0;

                    if (Double.TryParse(x_Staff_ID, out Staff_ID))
                    {
                        if (dtIn.Columns.Contains("x_Date_Worked"))
                        {
                            if (dtIn.Rows[i]["x_Date_Worked"].ToString().Trim().Length < 1)
                            {
                                dtIn.Rows[i]["x_Date_Worked"] = System.DateTime.Today.ToString("yyyy-MM-dd");
                            }
                        }
                        if (dtIn.Columns.Contains("x_Hours_Actual"))
                        {
                            if (dtIn.Rows[i]["x_Hours_Actual"].ToString().Trim().Length < 1)
                            {
                                dtIn.Rows[i]["x_Hours_Actual"] = "1";
                            }
                        }
                        if (dtIn.Columns.Contains("x_Work_Type"))
                        {
                            if (dtIn.Rows[i]["x_Work_Type"].ToString().Trim().Length < 1)
                            {
                                if (dtIn.Columns.Contains("Expenses"))
                                {
                                    if (dtIn.Rows[i]["Expenses"].ToString().Trim().Length > 0)
                                    {
                                        dtIn.Rows[i]["x_Work_Type"] = "76";
                                        dtIn.Rows[i]["x_Staff_Rate"] = dtIn.Rows[i]["Expenses"].ToString().Trim();
                                    }
                                }
                                else if (dtIn.Columns.Contains("Per diem"))
                                {
                                    if (dtIn.Rows[i]["Per diem"].ToString().Trim().Length > 0)
                                    {
                                        dtIn.Rows[i]["x_Work_Type"] = "73";
                                        dtIn.Rows[i]["x_Staff_Rate"] = dtIn.Rows[i]["Per diem"].ToString().Trim();
                                    }
                                }
                                else if (dtIn.Columns.Contains("Reimbursement"))
                                {
                                    if (dtIn.Rows[i]["Reimbursement"].ToString().Trim().Length > 0)
                                    {
                                        dtIn.Rows[i]["x_Work_Type"] = "70";
                                        dtIn.Rows[i]["x_Staff_Rate"] = dtIn.Rows[i]["Reimbursement"].ToString().Trim();
                                    }
                                }
                            }
                        }
                        
                    }
                    else
                    {
                        dtIn.Rows[i].Delete();
                    }
 
                }

                dtIn.AcceptChanges();
                dgvTransactionData.DataSource = dtIn;
                cvi.InputTable = dtIn;
                cvi.InputFormat = "BLUEPRINT";
                cvi.ProjectId = this.ProjectId;
                cvi.ProjectName = this.ProjectName;
                cvi.ContractId = this.ContractId;
                cvi.ContractName = this.ContractName;
                cvi.ClientId = this.ClientId;
                cvi.ClientName = this.ClientName;
                cvi.FileName = this.tbxExcelSpreadsheetToImport.Text.TrimEnd();
                cvi.CreateTimecardUpload_Blueprint(sender, e);
                cvi.GetExceptions();
                this.Text = "Validation finished...";
                return;
            }
            else
            {
            cvi.FileName = tbxExcelSpreadsheetToImport.Text.Trim();
            if (String.IsNullOrEmpty(cvi.ContractId))
            {
                //if (dgvContractList.CurrentCell != null)
                //{
                //    if (this.ClientId.Equals(""))
                //    {
                DataTable dtContracts = (DataTable)dgvContractList.DataSource;
                DataGridViewCell cell = dgvContractList.CurrentCell;
                if (cell != null)
                {
                    if (dtContracts.Columns.Contains("idContract"))
                        this.ContractId = dgvContractList.CurrentRow.Cells["idContract"].Value.ToString();
                    else
                        this.ContractId = dgvContractList.CurrentRow.Cells["Contract_Id"].Value.ToString();
                    cvi.ContractId = this.ContractId;
                    this.ContractName = dgvContractList.CurrentRow.Cells["contract_name"].Value.ToString();
                    cvi.ContractName = this.ContractName;
                    if (dtContracts.Columns.Contains("idClient"))
                        this.ClientId = dgvContractList.CurrentRow.Cells["idClient"].Value.ToString();
                    else
                        this.ClientId = dgvContractList.CurrentRow.Cells["Client_Id"].Value.ToString();
                    cvi.ClientId = this.ClientId;
                    this.ClientName = dgvContractList.CurrentRow.Cells["Client_Name"].Value.ToString();
                    cvi.ClientName = this.ClientName;
                    if (dtContracts.Columns.Contains("idEor"))
                        cvi.idEor = Convert.ToInt32(dgvContractList.CurrentRow.Cells["idEor"].Value.ToString());
                    else
                        cvi.idEor = Convert.ToInt32(dgvContractList.CurrentRow.Cells["Eor_Id"].Value.ToString());
                    if (String.IsNullOrEmpty(cvi.StartOfWorkWeek))
                    {
                        cvi.StartOfWorkWeek = dgvContractList.CurrentRow.Cells["time_card_sow"].Value.ToString();
                    }
                }

                //   }
                //}
                /*
                DataGridViewCell cell = dgvContractList.CurrentCell;
                this.ContractId = this.dtContractList.Rows[cell.RowIndex]["idContract"].ToString();
                this.ContractName = this.dtContractList.Rows[cell.RowIndex]["contract_name"].ToString();
                this.ClientId = this.dtContractList.Rows[cell.RowIndex]["idClient"].ToString();
                this.ClientName = this.dtContractList.Rows[cell.RowIndex]["Client_Name"].ToString();
                 */
                //DataGridViewCellEventArgs args = new DataGridViewCellEventArgs(cell.ColumnIndex, cell.RowIndex);
                //dgvContractList_CellClick(sender, args);
            }
            cvi.DefaultInterfaceFormatSettings = cvi.GetDefaultInterfaceFormatSettings(cvi.InputFormat);
            DataTable dtProjects = (DataTable)dgvProjectLocations.DataSource;
            if (this.dgvProjectLocations.CurrentCell != null)
            {
                DataGridViewCell cell = dgvProjectLocations.CurrentCell;
                if (String.IsNullOrEmpty(cvi.ProjectId))
                {
                    if (dtProjects.Columns.Contains("idProject"))
                        this.ProjectId = dgvProjectLocations["idProject", cell.RowIndex].Value.ToString();
                    else
                        this.ProjectId = dgvProjectLocations["Project_Id", cell.RowIndex].Value.ToString();
                    cvi.ProjectId = this.ProjectId;
                    cvi.DefaultCostGroupSettings = cvi.GetCostGroupSettings(cvi.ProjectId);
                }
                else
                {
                    cvi.DefaultCostGroupSettings = cvi.GetCostGroupSettings(this.ProjectId);
                }
                if (String.IsNullOrEmpty(cvi.ProjectName))
                {
                    this.ProjectName = dgvProjectLocations["Proj_Name", cell.RowIndex].Value.ToString();
                    cvi.ProjectName = this.ProjectName;
                }
                if (String.IsNullOrEmpty(cvi.WorkState))
                {
                    this.WorkState = dgvProjectLocations["state", cell.RowIndex].Value.ToString();
                    cvi.WorkState = this.WorkState;
                }
                if (String.IsNullOrEmpty(cvi.WorkZip))
                {

                    this.WorkZip = dgvProjectLocations["zip", cell.RowIndex].Value.ToString();
                    cvi.WorkZip = this.WorkZip;
                }
                if (String.IsNullOrEmpty(cvi.WorkCountry))
                {

                    this.WorkCountry = dgvProjectLocations["country", cell.RowIndex].Value.ToString();
                    cvi.WorkCountry = this.WorkCountry;
                }

                if (String.IsNullOrEmpty(cvi.WorkStreet))
                {
                    if (dtProjects.Columns.Contains("address_1"))
                        WorkStreet = dgvProjectLocations["address_1", cell.RowIndex].Value.ToString().Trim();
                    else
                        WorkStreet = dgvProjectLocations["Addr_Line_1", cell.RowIndex].Value.ToString().Trim();
                    cvi.WorkStreet = WorkStreet;
                }
                if (String.IsNullOrEmpty(cvi.WorkCity))
                {
                    WorkCity = dgvProjectLocations["city", cell.RowIndex].Value.ToString().Trim();
                    cvi.WorkCity = WorkCity;
                }



                /* 2013-12-18
                this.ProjectId = this.dtProjectList.Rows[cell.RowIndex]["idProject"].ToString();
                this.ProjectName = this.dtProjectList.Rows[cell.RowIndex]["Proj_Name"].ToString();
                this.WorkState = this.WorkZip = this.dtProjectList.Rows[cell.RowIndex]["state"].ToString();
                this.WorkZip = this.dtProjectList.Rows[cell.RowIndex]["zip"].ToString();
                this.WorkCountry = this.dtProjectList.Rows[cell.RowIndex]["country"].ToString();
                */
                //DataGridViewCellEventArgs args = new DataGridViewCellEventArgs(cell.ColumnIndex, cell.RowIndex);
                //dgvProjectLocations_CellClick(sender, args);
            }

            // this.LoadInterfaceUploadSettings();

                DataTable dtSSN = cvi.GetEmployeeSSNList((DataTable)dgvTransactionData.DataSource, "SSN", "EmployeeID");
                cvi.SSNList = dtSSN.Copy();
                System.Console.WriteLine("distinct SSNs = {0}, transactional row count = {1}\n\n", dtSSN.Rows.Count, ((DataTable)dgvTransactionData.DataSource).Rows.Count);
                DataTable dtEEList = cvi.CreateEmployeeList(this.idEor, dtSSN);
                try
                {
                    dgvEEList.DataSource = (DataTable)dtEEList.Copy();
                }
                catch (Exception ex99)
                {
                    System.Console.WriteLine(ex99.Message);
                }
                dgvTesting.DataSource = cvi.GetClientProductionJobNumbersFromTimecards((DataTable)dgvTransactionData.DataSource);
                DataTable dtTimecards = (DataTable)dgvTransactionData.DataSource;
                System.Console.WriteLine("{0} {1} {2}", cmbInputFormat.SelectedIndex, dtIncomingInterfaceList.Rows[cmbInputFormat.SelectedIndex]["description"].ToString(), dtIncomingInterfaceList.Rows[cmbInputFormat.SelectedIndex]["idIncoming_interface"].ToString());
                dtIncomingInterfaceColumnMapping = cvi.GetIncomingInterfaceColumnMapping(cvi.InputFormat);
                System.Console.WriteLine("column mapping: row count={0}", dtIncomingInterfaceColumnMapping.Rows.Count);

                DataTable dtMapped = new DataTable();
                switch (cvi.InputFormat)
                {
                    case "MU-{TOUR}-Horizontal":
                        DataTable dtRemoveBlank = (DataTable)dgvTransactionData.DataSource;
                        for (int y = 0; y < dtRemoveBlank.Rows.Count; y++)
                        {
//                            int blankCells = 0;
//                            for (int x = 0; x < dtRemoveBlank.Columns.Count; x++)
//                            {
                                String value0 = dtRemoveBlank.Rows[y][0].ToString().Trim();
                                String value1 = dtRemoveBlank.Rows[y][1].ToString().Trim();
                                String value5 = dtRemoveBlank.Rows[y][5].ToString().Trim();
                                if (value1.Equals(String.Empty) && value5.Equals(String.Empty))
                                {
                                    // blankCells++;
                                    dtRemoveBlank.Rows[y].Delete();
                                    
                                }
                                if (value0.Equals("NAME", StringComparison.CurrentCultureIgnoreCase))
                                {
                                    // header row
                                    // need to skip the next three rows
                                    y += 3;
                                }
//                            }
                        }

                        dtRemoveBlank.AcceptChanges();

                        if (dtRemoveBlank.Columns.Contains("SSN"))
                        {
                            dtRemoveBlank.Columns.Remove("SSN");
                        }

                        for (int x = 0; x < dtRemoveBlank.Columns.Count; x++)
                        {
                            try
                            {
                                dtRemoveBlank.Columns[x].ColumnName = dtRemoveBlank.Rows[0][x].ToString();
                            }
                            catch (Exception exCol)
                            {
                                System.Console.WriteLine("Exception caught:  {0}\r\n{1}", exCol.Message, exCol.InnerException);
                            }
                        }
                        dtRemoveBlank.Columns.Add("week_start_date", Type.GetType("System.DateTime"));
                        dtRemoveBlank.Columns.Add("week_end_date", Type.GetType("System.DateTime"));
                        dtRemoveBlank.Columns.Add("work_start_date", Type.GetType("System.DateTime"));
                        dtRemoveBlank.Columns.Add("work_end_date", Type.GetType("System.DateTime"));
                        dtRemoveBlank.Columns.Add("work_state", Type.GetType("System.String"));
                        dtRemoveBlank.Columns.Add("work_zip", Type.GetType("System.String"));
                        dtRemoveBlank.Columns.Add("amount", Type.GetType("System.Decimal"));
                        dtRemoveBlank.AcceptChanges();
                        for (int y = 3; y < dtRemoveBlank.Rows.Count; y++)
                        {
                            if (dtRemoveBlank.Rows[y]["SSN"].ToString().Trim().Length == 0)
                            {
                                dtRemoveBlank.Rows[y].Delete();
                            }
                        }
                        dtRemoveBlank.AcceptChanges();

                        for (int x = 0; x < dtRemoveBlank.Columns.Count; x++)
                        {
                            System.Console.WriteLine("column: {0}\tName: {1}\tType: {2}\r\n", x, dtRemoveBlank.Columns[x].ColumnName, dtRemoveBlank.Columns[x].DataType.ToString());
                        }


                        DataTable dtRowFormat = dtRemoveBlank.Clone();
                        for (int y = 3; y < dtRemoveBlank.Rows.Count; y++)
                        {
                            for (int x = 0; x < dtRemoveBlank.Columns.Count; x++)
                            {
                                String column_name = dtRemoveBlank.Columns[x].ColumnName.ToString().Trim();
                                if (column_name.Equals("NAME", StringComparison.CurrentCultureIgnoreCase) ||
                                    column_name.Equals("SSN", StringComparison.CurrentCultureIgnoreCase) ||
                                    column_name.Equals("Home ZIP", StringComparison.CurrentCultureIgnoreCase) ||
                                    column_name.Equals("Position", StringComparison.CurrentCultureIgnoreCase) ||
                                    column_name.Equals("CostCode", StringComparison.CurrentCultureIgnoreCase) ||
                                    column_name.Equals("Total", StringComparison.CurrentCultureIgnoreCase)
                                    )
                                {
                                    // employee identifier columns
                                }
                                else if (column_name.Equals("Per Diem - Non Taxable", StringComparison.CurrentCultureIgnoreCase) ||
                                    column_name.Equals("Per Diem-Taxable", StringComparison.CurrentCultureIgnoreCase) ||
                                    column_name.Equals("Advance", StringComparison.CurrentCultureIgnoreCase) ||
                                    column_name.Equals("Per-Diem Advance", StringComparison.CurrentCultureIgnoreCase) ||
                                    column_name.Equals("Misc Deductions", StringComparison.CurrentCultureIgnoreCase) ||
                                    column_name.Equals("Reimbursement", StringComparison.CurrentCultureIgnoreCase) ||
                                    column_name.Equals("401K", StringComparison.CurrentCultureIgnoreCase)
                                    )
                                {
                                    // other earnings columns
                                    String value = dtRemoveBlank.Rows[y][x].ToString();
                                }
                                else
                                {

                                    DateTime dConvertedValue = new DateTime();
                                    System.Console.WriteLine("column{0} x row{1}\n", x, y);
                                    String value = dtRemoveBlank.Rows[0][x].ToString();
                                    Boolean bResult = DateTime.TryParse(value, out dConvertedValue);
                                    if (bResult.Equals(true))
                                    {
                                        try
                                        {
                                            String dtWorkDate = dConvertedValue.ToString("yyyy-MM-dd HH:mm");
                                            DataRow dr = dtRemoveBlank.Rows[y];
                                            dr["work_start_date"] = dtWorkDate;
                                            dr["work_end_date"] = dtWorkDate;
                                            dr["work_state"] = dtRemoveBlank.Rows[1][x].ToString();
                                            if (dr["work_state"].ToString().Equals("HS"))
                                                dr["work_zip"] = dtRemoveBlank.Rows[y]["Home ZIP"].ToString();
                                            else 
                                                dr["work_zip"] = dtRemoveBlank.Rows[2][x].ToString();
                                            value = dtRemoveBlank.Rows[y][x].ToString().Trim();
                                            if (cvi.IsNumber(value))
                                            {
                                                dr["amount"] = Convert.ToDecimal(value);
                                                dtRowFormat.ImportRow(dr);
                                            }
                                        }
                                        catch (Exception exRowImport)
                                        {
                                            System.Console.WriteLine("Exception: {0}\r\n{1}\r\n{2}\r\n", exRowImport.Source, exRowImport.Message, exRowImport.InnerException);
                                        }
                                    }
                                    else if (cvi.IsAlpha(value))
                                    {
                                    }
                                    else
                                    {
                                        try
                                        {
                                            Double nExcelDateTime = Convert.ToDouble(value);
                                            String strConvertedDateTime = DateTime.FromOADate(nExcelDateTime).ToString();
                                            bResult = DateTime.TryParse(strConvertedDateTime, out dConvertedValue);
                                            if (bResult.Equals(true))
                                            {
                                                String dtWorkDate = strConvertedDateTime;
                                                DataRow dr = dtRemoveBlank.Rows[y];
                                                dr["work_start_date"] = dtWorkDate;
                                                dr["work_end_date"] = dtWorkDate;
                                                dr["work_state"] = dtRemoveBlank.Rows[1][x].ToString();
                                                if (dr["work_state"].ToString().Equals("HS"))
                                                    dr["work_zip"] = dtRemoveBlank.Rows[y]["Home ZIP"].ToString();
                                                else
                                                    dr["work_zip"] = dtRemoveBlank.Rows[2][x].ToString();
                                                value = dtRemoveBlank.Rows[y][x].ToString().Trim();
                                                if (cvi.IsNumber(value))
                                                {
                                                    dr["Amount"] = Convert.ToDecimal(value);
                                                    dtRowFormat.ImportRow(dr);
                                                }
                                            }
                                        }
                                        catch (Exception exDate)
                                        {
                                            System.Console.WriteLine("error caught: {0}{1}", exDate.Message, exDate.InnerException);
                                        }
                                    }
                                }
                            }
                        }
                        dtRemoveBlank.AcceptChanges();
                        dtRowFormat.AcceptChanges();
                        dgvTransactionData.DataSource = dtRowFormat;
                        break;
                    case "WB-WARN23-AC":
                    case "WB-WARN23-OA":
                    case "WB-WARN23":
                        // dtMapped = cvi.RenameWBColumnHeaders((DataTable)dgvTransactionData.DataSource);
                        dtMapped = cvi.RenameColumnHeaders((DataTable)dgvTransactionData.DataSource, dtIncomingInterfaceColumnMapping);
                        dtMapped = cvi.FixTimecardHourlyRates(dtMapped);
                        dgvTestData.DataSource = dtMapped;
                        // return;
                        break;
                    case "EMPLOYEE":
                        dtMapped = cvi.RenameColumnHeaders((DataTable)dgvTransactionData.DataSource, dtIncomingInterfaceColumnMapping);
                        dgvTestData.DataSource = dtMapped;
                        break;
                    default:
                        dtMapped = cvi.RenameColumnHeaders((DataTable)dgvTransactionData.DataSource, dtIncomingInterfaceColumnMapping);
                        break;
                }



                dtMapped = cvi.RenameColumnHeaders((DataTable)dgvTransactionData.DataSource, dtIncomingInterfaceColumnMapping);
                dtMapped = cvi.AddMissingColumnsToTimecards(dtMapped);



                // 2015-06-09: added
                
                switch (cvi.InputFormat)
                {
                    case "BARRY":
                        DataTable dtCostCodes = new DataTable();
                        dtMapped = cvi.SetParseAndReformatBarryFialkInputFile(dtMapped, (DataTable) dgvContractList.DataSource, (DataTable) dgvProjectLocations.DataSource, out dtCostCodes);
                        BarryFialkCostcode bfcc = new BarryFialkCostcode();
                        bfcc.CostCodeInputTable = dtCostCodes;
                        bfcc.CostCodeOutputTable(ref dtCostCodes);
                        bfcc.TheParentForm = this;
                        bfcc.ProjectLocationsInputTable = (DataTable)dgvProjectLocations.DataSource;
                        bfcc.Show();

                        IFBarryFialk_FillMasterFileData();
                        break;
                    case "WB-WARN23-AC":
                    case "WB-WARN23-OA":
                    case "WB-WARN23":
                        dtMapped = cvi.FixTimecardHourlyRates(dtMapped);
                        dtMapped = cvi.SetBasicProjectContractValues(dtMapped);
                        dtMapped = cvi.SetClientProductionJobNumbers(dtMapped);
                        dgvTestData.DataSource = dtMapped;
                        dtMapped = cvi.SetWorkDates(dtMapped);
                        // DataTable dtMapped = (DataTable) dgvTestData.DataSource;
                        System.Console.WriteLine(cvi.ProjectId);
                        break;
                    case "EMPLOYEE":
                        if (dtMapped.Rows.Count == 0)
                        {
                            cvi.AddBlankTimecardRow(ref dtMapped);
                        }
                        dtMapped = cvi.SetBasicProjectContractValues(dtMapped);
                        SetEnabledState(4);
                        break;
                    default:
                        //dtMapped = cvi.AddMissingColumnsToTimecards(dtMapped);
                        dgvTestData.DataSource = dtMapped;
                        System.Console.WriteLine("initial row count = {0}\n", dtMapped.Rows.Count);
                        dtMapped = cvi.FixEmployeeSSN(dtMapped);
                        System.Console.WriteLine("after fix employees row count = {0}\n", dtMapped.Rows.Count);
                        // dtMapped = cvi.RemoveEmployeesFromTimecards(dtMapped, 9, 10);
                        System.Console.WriteLine("after remove employees from timecards row count = {0}\n", dtMapped.Rows.Count);
                        dtMapped = cvi.RemoveZeroEarningsFromTimecards(dtMapped, dtIncomingInterfaceColumnMapping);
                        System.Console.WriteLine("after remove zero earnings row count = {0}\n", dtMapped.Rows.Count);
                        dtMapped = cvi.SetWorkDates(dtMapped);
                        System.Console.WriteLine("after set work dates row count = {0}\n", dtMapped.Rows.Count);
                        dtMapped = cvi.FixTimecardHourlyRates(dtMapped);
                        System.Console.WriteLine("after fix hourly rates row count = {0}\n", dtMapped.Rows.Count);
                        dgvTestData.DataSource = dtMapped;

                        // DataTable dtMapped = (DataTable) dgvTestData.DataSource;
                        System.Console.WriteLine(cvi.ProjectId);
                        //            cvi.ProjectId = this.ProjectId;
                        //            cvi.ProjectName = this.ProjectName;
                        //            System.Console.WriteLine(cvi.WorkZip);
                        dtMapped = cvi.SetBasicProjectContractValues(dtMapped);
                        // 2016-08-18
                        dtMapped = cvi.SetClientProductionJobNumbers(dtMapped);
                        break;
                }

                //  cvi.AddCostCodesToCapsPay(dtMapped);

                cvi.AddMissingPerfTypesToErrorLog(dtMapped);
                dgvErrorLog.DataSource = cvi.ErrorLog;
                //            dgvTestData.DataSource = dtMapped;
                cvi.ValidateWorkStartWorkEndDates(dtMapped);
                dgvTransactionData.DataSource = dtMapped;
                if (!cvi.InputFormat.Equals("EMPLOYEE"))
                {
                    dgvEmployees.DataSource = cvi.EmployeeList;
                }
                DataTable dtData = (DataTable)dgvTransactionData.DataSource;
                if (dtData != null)
                {
                    if (dtData.Rows.Count > 0)
                    {
                        if (dtData.Columns.Contains("loc_code"))
                        {
                            for (int i = 0; i < dtData.Rows.Count; i++)
                            {
                                dtData.Rows[i]["loc_code"] = ProjectLocation;
                            }
                        }
                    }
                }


                this.Text = "finished validating...";
            /*
            try
            {
                ReportViewer.frmReport rpt = new ReportViewer.frmReport();
                rpt.Text = "Interface Exceptions";
                rpt.CrystalReportName = Application.StartupPath + "\\tjinterfaceexceptions.rpt";
                rpt.ResultTable = dtMapped;
                rpt.Show();
                rpt.Visible = true;
                rpt.ShowReport();
            }
            catch (Exception ex4)
            {
                MessageBox.Show("Error: " + ex4.Message);
            }
            */



            /*
            dtMapped.Columns.Add("new_date", Type.GetType("System.String"));
            dgvTestData.DataSource = dtMapped;
            
            if (dtTimecards.Columns.Contains("Date"))
            {
                System.Console.WriteLine("dtTimecards->Date: datatype for Date: {0}", dtTimecards.Rows[0]["Date"].GetType());
            }

            if (dtTimecards.Columns.Contains("Start Date"))
            {
                System.Console.WriteLine("dtTimecards->Start Date: datatype for Start Date: {0}", dtTimecards.Rows[0]["Start Date"].GetType());
            }
            if (dtTimecards.Columns.Contains("Start"))
            {
                System.Console.WriteLine("dtTimecards->Start: datatype for Start: {0}", dtTimecards.Rows[0]["Start"].GetType());
            }

            if (dtMapped.Columns.Contains("work_start_date"))
            {
                System.Console.WriteLine("dtMapped->work_start_date: datatype for work_start_date: {0}", dtMapped.Rows[0]["work_start_date"].GetType());
            }
             */
            return;
            if (rbtnEmployees.Checked.Equals(true)) UploadEmployees(sender, e);
            else
            {
                CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
                System.Data.SqlClient.SqlConnection con = new System.Data.SqlClient.SqlConnection();
                con.ConnectionString = appSettings.conDBServer.Replace("{0}", cmbReadServerList.Text.ToString().Trim()).Replace("{1}", cmbReadDatabase.SelectedValue.ToString().Trim()); ;
                string strSBatch = "dbo.tj_interface_upload_add_batch";
                string strSProc = "dbo.tj_interface_add_timecard";
                try
                {
                    con.Open();
                    if (con.State == ConnectionState.Open)
                    {
                        System.Data.SqlClient.SqlCommand cmdBatch = new System.Data.SqlClient.SqlCommand();
                        cmdBatch.Connection = con;
                        cmdBatch.CommandType = CommandType.StoredProcedure;
                        cmdBatch.CommandText = strSBatch;
                        cmdBatch.Parameters.Add("@cinterfaceid", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                        cmdBatch.Parameters.Add("@cfilename", SqlDbType.VarChar).Direction = ParameterDirection.Input;
                        cmdBatch.Parameters.Add("@cjobno", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                        cmdBatch.Parameters.Add("@ctransno", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                        cmdBatch.Parameters.Add("@cremarks", SqlDbType.VarChar).Direction = ParameterDirection.Input;
                        cmdBatch.Parameters.Add("@nbatchid", SqlDbType.Int).Direction = ParameterDirection.Output;
                        cmdBatch.Parameters.Add("@cadded_by", SqlDbType.VarChar).Direction = ParameterDirection.Input;

                        cmdBatch.Parameters["@cinterfaceid"].Value = "CAPSImport";
                        cmdBatch.Parameters["@cfilename"].Value = m_ImportFile;
                        cmdBatch.Parameters["@cjobno"].Value = tbxJobNo.Text.Trim();
                        cmdBatch.Parameters["@ctransno"].Value = tbxTransNo.Text.Trim();
                        cmdBatch.Parameters["@cremarks"].Value = "";
                        cmdBatch.Parameters["@cadded_by"].Value = Environment.UserDomainName + @"\" + Environment.UserName;
                        cmdBatch.ExecuteNonQuery();
                        int nBatchId = Convert.ToInt32(cmdBatch.Parameters["@nbatchid"].Value.ToString());
                        System.Console.Write("Batch #{0}\n", nBatchId);
                        cbxBatchNumber.Text = nBatchId.ToString().Trim();

                        System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                        cmd.Connection = con;
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.CommandText = strSProc;
                        cmd.Parameters.Add("@cempno", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@cworkdiv", SqlDbType.Char, 20).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@cworkdept", SqlDbType.Char, 20).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@cprojectgl", SqlDbType.Char, 20).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@cjobgl", SqlDbType.Char, 20).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@dworkstart", SqlDbType.DateTime).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@dworkend", SqlDbType.DateTime).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@nunits", SqlDbType.Decimal).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@cearncode", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@nrate", SqlDbType.Decimal).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@cdedcode", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@cunionno", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@cconttype", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@cperftype", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@cwccode", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@cdeptno", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@cpayperiod", SqlDbType.Char, 2).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@nscale", SqlDbType.Decimal).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@cengageid", SqlDbType.Char, 12).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@nbatchid", SqlDbType.Int).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@cjobno", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@ctransno", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@cadded_by", SqlDbType.VarChar).Direction = ParameterDirection.Input;
                        cmd.Parameters.Add("@ccostcode", SqlDbType.VarChar).Direction = ParameterDirection.Input;
                        cmd.Parameters["@cadded_by"].Value = Environment.UserDomainName + @"\" + Environment.UserName;
                        cmd.Parameters["@nbatchid"].Value = nBatchId;
                        cmd.Parameters["@cjobno"].Value = tbxJobNo.Text.Trim();
                        cmd.Parameters["@ctransno"].Value = tbxTransNo.Text.Trim();

                        for (int i = 0; i < dtInput.Columns.Count; i++)
                        {
                            System.Console.WriteLine("c{0}, Type={1}, Name={2}\n", i, dtInput.Columns[i].DataType.Name.ToString(), dtInput.Columns[i].ColumnName);
                        }
                        for (int i = 0; i < dtInput.Rows.Count; i++)
                        { //SSN,DIV,DEPT,PROJECT,JOB,DWORKSTART,DWORKEND,NUNITS,EARN_CODE,NRATE,DED_CODE,CUNIONNO,CONTTYPE,
                            // CPERFTYPE,CWCCODE,CDEPTNO,CPAYPERIOD,NSCALE,ENGAGEMENT
                            this.Text = "Validating timecard: " + i.ToString() + " of " + dtInput.Rows.Count.ToString();
                            cmd.Parameters["@cempno"].Value = dtInput.Rows[i]["SSN"].ToString();
                            cmd.Parameters["@cworkdiv"].Value = dtInput.Rows[i]["DIV"].ToString();
                            cmd.Parameters["@cworkdept"].Value = dtInput.Rows[i]["DEPT"].ToString();
                            cmd.Parameters["@cprojectgl"].Value = dtInput.Rows[i]["PROJECT"].ToString();
                            cmd.Parameters["@cjobgl"].Value = dtInput.Rows[i]["JOB"].ToString();
                            cmd.Parameters["@dworkstart"].Value = dtInput.Rows[i]["DWORKSTART"].ToString();
                            cmd.Parameters["@dworkend"].Value = dtInput.Rows[i]["DWORKEND"].ToString();
                            cmd.Parameters["@nunits"].Value = dtInput.Rows[i]["NUNITS"].ToString();
                            cmd.Parameters["@cearncode"].Value = dtInput.Rows[i]["EARN_CODE"].ToString();
                            cmd.Parameters["@nrate"].Value = dtInput.Rows[i]["NRATE"].ToString();
                            cmd.Parameters["@cdedcode"].Value = dtInput.Rows[i]["DED_CODE"].ToString();
                            cmd.Parameters["@cunionno"].Value = dtInput.Rows[i]["CUNIONNO"].ToString();
                            cmd.Parameters["@cconttype"].Value = dtInput.Rows[i]["CONTTYPE"].ToString();
                            cmd.Parameters["@cperftype"].Value = dtInput.Rows[i]["CPERFTYPE"].ToString();
                            cmd.Parameters["@cwccode"].Value = dtInput.Rows[i]["CWCCODE"].ToString();
                            cmd.Parameters["@cdeptno"].Value = dtInput.Rows[i]["CDEPTNO"].ToString();
                            cmd.Parameters["@cpayperiod"].Value = dtInput.Rows[i]["CPAYPERIOD"].ToString();
                            cmd.Parameters["@nscale"].Value = dtInput.Rows[i]["NSCALE"].ToString();
                            cmd.Parameters["@cengageid"].Value = dtInput.Rows[i]["ENGAGEMENT"].ToString();
                            if (dtInput.Columns.Contains("COSTCODE"))
                                cmd.Parameters["@ccostcode"].Value = dtInput.Rows[i]["COSTCODE"].ToString();
                            else
                                cmd.Parameters["@ccostcode"].Value = "";
                            cmd.ExecuteNonQuery();
                            Application.DoEvents();
                        }
                        /*
                        System.Data.SqlClient.SqlCommand cmdMapDivDept = new System.Data.SqlClient.SqlCommand("[dbo].[tj_interface_map_home_div_dept]");
                        cmdMapDivDept.CommandType = CommandType.StoredProcedure;
                        cmdMapDivDept.Connection = con;
                        cmdMapDivDept.Parameters.Add("@nbatchid", SqlDbType.Int).Direction = ParameterDirection.Input;
                        cmdMapDivDept.Parameters["@nbatchid"].Value = nBatchId;
                        cmdMapDivDept.ExecuteNonQuery();
                         * */
                        con.Close();
                        this.Text = "Finished validating " + dtInput.Rows.Count.ToString() + " timecards";
                        SetEnabledState(3);
                    }
                }
                catch (Exception ex2)
                {
                    MessageBox.Show("Error while processing timecards: " + ex2.Message);
                }
            }
            }
        }

        private void label1_Click(object sender, EventArgs e)
        {

        }

        private void cmbInputFormat_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (cmbInputFormat.SelectedIndex > -1)
            {
                 cvi.InputFormat = dtIncomingInterfaceList.Rows[cmbInputFormat.SelectedIndex]["idIncoming_interface"].ToString();
                // cvi.InputFormat();
            }
        }


        /*        
                private void btnPostFromTempToTJ_Click(object sender, EventArgs e)
                {
                    CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
                    System.Data.SqlClient.SqlConnection con = new System.Data.SqlClient.SqlConnection();
                    con.ConnectionString = appSettings.conDBServer.Replace("{0}", cmbServerList.Text.ToString().Trim()).Replace("{1}", cmbCompanyList.SelectedValue.ToString().Trim());;
                    string strSProc;
                    if (rbtnTimecards.Checked.Equals(true))
                    {
                        strSProc = "[dbo].[tj_interface_post_to_tjemptrans]";
                        if (tbxJobNo.Text.Trim().Length == 0)
                        {
                            MessageBox.Show("Job Number is missing");
                            return;
                        }
                    }
                    else
                        strSProc = "[dbo].[tj_interface_post_to_ppempy]";
                    try
                    {
                        con.Open();
                        if (con.State == ConnectionState.Open)
                        {
                            if (rbtnTimecards.Checked.Equals(true))
                            {
                                System.Data.SqlClient.SqlCommand cmdJobExists = new System.Data.SqlClient.SqlCommand();
                                cmdJobExists.Connection = con;
                                cmdJobExists.CommandType = CommandType.Text;
                                cmdJobExists.CommandText = "SELECT COUNT(*) AS trans_count FROM tjmast WHERE cjobno = " + tbxJobNo.Text.Trim() + "";
                                System.Data.SqlClient.SqlDataReader readerJobExists = cmdJobExists.ExecuteReader();
                                if (readerJobExists.HasRows)
                                {
                                    readerJobExists.Read();
                                    System.Console.WriteLine(readerJobExists["trans_count"].ToString());
                                    int nJobCount = Convert.ToInt32(readerJobExists["trans_count"].ToString());
                                    if (nJobCount < 1) throw new Exception("Invalid Job #" + tbxJobNo.Text.Trim());
                                }
                                else throw new Exception("Invalid Job #" + tbxJobNo.Text.Trim());
                                readerJobExists.Close();
                            }
                            if (rbtnTimecards.Checked.Equals(true))
                            {
                                System.Data.SqlClient.SqlCommand cmdJobExists = new System.Data.SqlClient.SqlCommand();
                                cmdJobExists.Connection = con;
                                cmdJobExists.CommandType = CommandType.Text;
                                cmdJobExists.CommandText = "SELECT COUNT(*) AS trans_count FROM tjtrans WHERE cjobno = " + tbxJobNo.Text.Trim() + "";
                                System.Data.SqlClient.SqlDataReader readerJobExists = cmdJobExists.ExecuteReader();
                                if (readerJobExists.HasRows)
                                {
                                    readerJobExists.Read();
                                    int nJobCount = Convert.ToInt32(readerJobExists["trans_count"].ToString());
                                    if (nJobCount < 1) throw new Exception("No Transactions under job #" + tbxJobNo.Text.Trim());
                                }
                                else throw new Exception("No Transactions under job #" + tbxJobNo.Text.Trim());
                                readerJobExists.Close();
                            }
                            if (rbtnTimecards.Checked.Equals(true) && (tbxTransNo.Text.Trim().Length > 0))
                            {
                                System.Data.SqlClient.SqlCommand cmdInvoiceExists = new System.Data.SqlClient.SqlCommand();
                                cmdInvoiceExists.Connection = con;
                                cmdInvoiceExists.CommandType = CommandType.Text;
                                cmdInvoiceExists.CommandText = "SELECT linvoice, cinvno, dtrans FROM tjtrans WHERE cjobno = " + tbxJobNo.Text.Trim() + " AND ctransno = " + tbxTransNo.Text.Trim();
                                System.Data.SqlClient.SqlDataReader readerInvoiceExists = cmdInvoiceExists.ExecuteReader();
                                if (readerInvoiceExists.HasRows)
                                {
                                    readerInvoiceExists.Read();
                                    string strInvoiceNumber = readerInvoiceExists["cinvno"].ToString();
                                    if (strInvoiceNumber.Trim().Length > 0)
                                    {
                                        throw new Exception("Job/Trans: has already been invoiced as invoice #" + strInvoiceNumber);
                                    }
                                }
                                readerInvoiceExists.Close();

                                System.Data.SqlClient.SqlCommand cmdJobTransExists = new System.Data.SqlClient.SqlCommand();
                                cmdJobTransExists.Connection = con;
                                cmdJobTransExists.CommandType = CommandType.Text;
                                cmdJobTransExists.CommandText = "SELECT COUNT(*) AS trans_count FROM tjemptrans WHERE cjobno = " + tbxJobNo.Text.Trim() + " AND ctransno = " + tbxTransNo.Text.Trim();
                                System.Data.SqlClient.SqlDataReader readerJobTransExists = cmdJobTransExists.ExecuteReader();
                                if (readerJobTransExists.HasRows)
                                {
                                    readerJobTransExists.Read();
                                    string strJobTrans = "Job/Trans# " + tbxJobNo.Text.Trim() + "/" + tbxTransNo.Text.Trim();
                                    int nLineItems = Convert.ToInt32(readerJobTransExists["trans_count"].ToString());
                                    if (nLineItems > 0)
                                    {
                                        DialogResult dgResult = MessageBox.Show(strJobTrans + " already has " + nLineItems.ToString() + " line items.  Do you wish to add these as well?", nLineItems.ToString() + " Existing Transactions In " + strJobTrans, MessageBoxButtons.YesNo);
                                        if (dgResult == DialogResult.No)
                                            throw new Exception("Nothing was added to: " + strJobTrans);
                                    }
                                }
                                readerJobTransExists.Close();
                            }

                            System.Data.SqlClient.SqlCommand cmdBatch = new System.Data.SqlClient.SqlCommand();
                            cmdBatch.Connection = con;
                            cmdBatch.CommandType = CommandType.StoredProcedure;
                            cmdBatch.CommandText = strSProc;
                            cmdBatch.Parameters.Add("@nbatchid", SqlDbType.Int).Direction = ParameterDirection.Input;
                            cmdBatch.Parameters["@nbatchid"].Value = Convert.ToInt32(cbxBatchNumber.Text.Trim());
                            if (strSProc.Equals("[dbo].[tj_interface_post_to_tjemptrans]"))
                            {
                                cmdBatch.Parameters.Add("@pcjobno", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                                cmdBatch.Parameters["@pcjobno"].Value = tbxJobNo.Text.Trim();
                                cmdBatch.Parameters.Add("@pctransno", SqlDbType.Char, 10).Direction = ParameterDirection.InputOutput;
                                cmdBatch.Parameters["@pctransno"].Value = tbxTransNo.Text.Trim();
                            }
                            else if (strSProc.Equals("[dbo].[tj_interface_post_to_ppempy]"))
                            {
                                cmdBatch.Parameters.Add("@nRecCount", SqlDbType.Int).Direction = ParameterDirection.InputOutput;
                                cmdBatch.Parameters["@nRecCount"].Value = 0;
                            }
                            System.Data.SqlClient.SqlDataReader reader = cmdBatch.ExecuteReader();
                            DataTable dtResults = new DataTable();
                            dtResults.Load(reader);
                            if (strSProc.Equals("[dbo].[tj_interface_post_to_tjemptrans]"))
                            {
                                System.Console.WriteLine("TransNo#={0}", cmdBatch.Parameters["@pctransno"].Value.ToString());
                                this.tbxTransNo.Text = cmdBatch.Parameters["@pctransno"].Value.ToString().Trim();
                                this.Text = "Finished transferring, Transaction Number is: " + this.tbxTransNo.Text;
                            }
                            else if (strSProc.Equals("[dbo].[tj_interface_post_to_ppempy]"))
                            {
                                this.Text = cmdBatch.Parameters["@nRecCount"].Value.ToString().Trim() + " Employee records transferred";
                            }
                            con.Close();
                            SetEnabledState(1);
                        }
                    }
                    catch (Exception ex3)
                    {
                        MessageBox.Show("Error transferring to AccountMate: " + ex3.Message);
                    }

               }
        */
        /*
                private void btnPostFromTempToTJ_Click(object sender, EventArgs e)
                {
                    string strBatchId;
                    DataGridViewSelectedRowCollection rows = this.dgvContractList.SelectedRows;

                    if (rows.Count == 0)
                    {
                        MessageBox.Show("Unable to transfer from TJ to CapsPay: No CapsPay contract has been selected.");

                    }
                    else
                    {
                        System.Console.WriteLine("{0}   {1}", rows[0].Cells["idClient"].Value, rows[0].Cells["idProject"].Value);
                        System.Console.WriteLine("{0}", rows.Count);
                        CVenueInterface cvi = new CVenueInterface();


                        if (this.tbxWorkZipCode.Text.Trim().Length > 0)
                        {
                            cvi.WorkZip = this.tbxWorkZipCode.Text.Trim();
                        }

                        cvi.ClientId = rows[0].Cells["idClient"].Value.ToString();
                        cvi.ProjectId = rows[0].Cells["idProject"].Value.ToString();
                        cvi.ProjectName = rows[0].Cells["Proj_Name"].Value.ToString();
                        cvi.ClientName = rows[0].Cells["Client_Name"].Value.ToString();

                        CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();

                        cvi.DestinationDatabase = this.cmbCPDatabaseList.Text;
                        cvi.DestinationServer = this.cmbCPServerList.Text;
                        cvi.DestinationUserId = appSettings.DestinationUserId;
                        cvi.DestinationPassword = appSettings.DestinationPassword;

                        //cvi.SourceDatabase = this.cmbAMDatabaseList.Text;
                        //cvi.SourceUserId = appSettings.SourceUserId;
                        //cvi.SourcePassword = appSettings.SourcePassword;
                        //cvi.SourceServer = this.cmbAMServerList.Text;

                        if (tbMain.SelectedIndex.Equals(3))
                        {
                            cvi.ContractId = "0";
                            cvi.ContractName = null;
                        }
                        else
                        {
                            if (rows[0].Cells["idContract"].Value != null)
                                cvi.ContractId = rows[0].Cells["idContract"].Value.ToString();
                            if (rows[0].Cells["Contract_Name"].Value != null)
                                cvi.ContractName = rows[0].Cells["Contract_Name"].Value.ToString();
                        }
                        cvi.FileName = tbxExcelSpreadsheetToImport.Text.Trim();
                        cvi.TimecardImportFileName = cvi.FileName;
                        cvi.Description = "CSV Interface";
                        cvi.CreateCapsPayBatchHeaderRecord();
                        strBatchId = cvi.BatchId;
                        cvi.WorkCity = this.tbxWorkCity.Text.Trim();
                        cvi.WorkState = this.tbxWorkState.Text.Trim();
                        cvi.WorkZip =  this.tbxWorkZipCode.Text.Trim();
                        DataTable dtTransactions = (DataTable) dgvTransactionData.DataSource;
                        cvi.ImportDataTableToCapsPay(dtTransactions);
                        cvi.CapsPayInvokeImporter();
                        MessageBox.Show(cvi.Status);
                    }
                }
                */


        private void cmbServerList_DropDown(object sender, EventArgs e)
        {

        }

        private void cmbServerList_ValueMemberChanged(object sender, EventArgs e)
        {

        }

        private void cmbServerList_SelectedValueChanged(object sender, EventArgs e)
        {
            this.Text = cmbReadServerList.SelectedValue.ToString();
            tsslReadServer.Text = cmbReadServerList.SelectedText;
            // dtCompanyList = new DataTable();
            // 2014-07-02
            // dtCompanyList = this.GetCompanyList();
            // if (dtCompanyList.Rows.Count > 0)
            // {
             //   cmbReadDatabase.DataSource = dtCompanyList;
             //   cmbReadDatabase.DisplayMember = "display";
             //   cmbReadDatabase.ValueMember = "server";
           // }
        }

        private void btnShowAllUploadsToTemp_Click(object sender, EventArgs e)
        {

        }

        private void btnExceptions_Click(object sender, EventArgs e)
        {
            // return;
            try
            {
                CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
                if (appSettings.CrystalReportsViewerEnabled.Equals(true))
                {
                    ReportViewer.frmReport rpt = new ReportViewer.frmReport();
                    rpt.Text = "Interface Exceptions";
                    rpt.CrystalReportName = Application.StartupPath + "\\tjinterfaceexceptions.rpt";
                    DataTable dtReport = cvi.ErrorLog.Copy();
                    rpt.ResultTable = dtReport;
                    rpt.Show();
                    rpt.Visible = true;
                    rpt.ShowReport();
                }
            }
            catch (Exception ex4)
            {
                MessageBox.Show("Error: " + ex4.Message + "\r\n" + ex4.InnerException.Message.ToString());
            }

        }

        private void btnUploadGLTransactions_Click(object sender, EventArgs e)
        {
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection con = new System.Data.SqlClient.SqlConnection();
            con.ConnectionString = appSettings.conDBServer.Replace("{0}", cmbReadServerList.Text.ToString().Trim()).Replace("{1}", cmbReadDatabase.SelectedValue.ToString().Trim()); ;
            string strSProc = "INSERT INTO gltrsn_beginning_balances (cacctid, cdescript, ndebit, ncredit, cyear, cpdno) SELECT @cacctid, @cdescript, @ndebit, @ncredit, @cyear, @cpdno";

            con.Open();
            if (con.State == ConnectionState.Open)
            {
                System.Data.SqlClient.SqlCommand cmdBatch = new System.Data.SqlClient.SqlCommand();
                cmdBatch.Connection = con;
                cmdBatch.CommandType = CommandType.Text;
                cmdBatch.CommandText = strSProc;
                cmdBatch.Parameters.Add("@cacctid", SqlDbType.Char, 30).Direction = ParameterDirection.Input;
                cmdBatch.Parameters.Add("@cdescript", SqlDbType.Char, 35).Direction = ParameterDirection.Input;
                cmdBatch.Parameters.Add("@ndebit", SqlDbType.Decimal).Direction = ParameterDirection.Input;
                cmdBatch.Parameters.Add("@ncredit", SqlDbType.Decimal).Direction = ParameterDirection.Input;
                cmdBatch.Parameters.Add("@cyear", SqlDbType.Char, 4).Direction = ParameterDirection.Input;
                cmdBatch.Parameters.Add("@cpdno", SqlDbType.Char, 2).Direction = ParameterDirection.Input;

                cmdBatch.Parameters["@cyear"].Value = "2014";
                cmdBatch.Parameters["@cpdno"].Value = " 0";

                for (int i = 0; i < dtInput.Rows.Count; i++)
                {
                    this.Text = "Importing: " + i.ToString() + " of " + dtInput.Rows.Count.ToString();
                    cmdBatch.Parameters["@cacctid"].Value = dtInput.Rows[i]["Account ID"].ToString();
                    if (dtInput.Columns.Contains("Account Description"))
                    {
                        cmdBatch.Parameters["@cdescript"].Value = dtInput.Rows[i]["Account Description"].ToString();
                    }
                    else
                    {
                        cmdBatch.Parameters["@cdescript"].Value = String.Empty;
                    }
                    if (dtInput.Rows[i]["Debit"].ToString().Trim().Length == 0)
                        cmdBatch.Parameters["@ndebit"].Value = 0;
                    else
                        cmdBatch.Parameters["@ndebit"].Value = Convert.ToDecimal(dtInput.Rows[i]["Debit"].ToString().Trim());
                    if (dtInput.Rows[i]["Credit"].ToString().Trim().Length == 0)
                        cmdBatch.Parameters["@ncredit"].Value = 0;
                    else
                        cmdBatch.Parameters["@ncredit"].Value = Convert.ToDecimal(dtInput.Rows[i]["Credit"].ToString().Trim());
                    cmdBatch.ExecuteNonQuery();
                }
            }
        }

        private void btnCreateT4AXMLFiles_Click(object sender, EventArgs e)
        {
            String strFullName = String.Empty, strFirstName = String.Empty, strLastName = String.Empty, strMiddleInitial = String.Empty;
            String strSSN = String.Empty, strPayerName = String.Empty, strPayerFEIN = String.Empty, strAddress = String.Empty, strTPID = String.Empty;
            Boolean bHeaderRowWritten = false;
            Boolean isLoanOut = false;
            int nSSN = 0, nRowsWritten = 0;
            decimal nTotalGrossIncome = 0, nTotalIncomeTaxDeducted = 0, nTotalTravelExpenses = 0;
            decimal nGrossIncome = 0, nIncomeTaxDeducted = 0, nTravelExpense = 0;
            System.IO.TextWriter fOut = new System.IO.StreamWriter(tbxExcelSpreadsheetToImport.Text.Trim() + ".xml");

            for (int i = 0; i < dtInput.Columns.Count; i++)
                System.Console.WriteLine("{0}=[{1}]\n", i, dtInput.Columns[i].ToString());
            System.Console.WriteLine(dtInput.Rows.Count);

            // ------- begin loop
            for (int i = 0; i < dtInput.Rows.Count; i++)
            {
//                try
//                {
                    if (dtInput.Columns.Contains("BOX 14"))
                        strSSN = dtInput.Rows[i]["BOX 14"].ToString();
                    else 
                        strSSN = dtInput.Rows[i]["US SSN/FEIN BOX 14"].ToString();

                    nSSN = Convert.ToInt32(strSSN.Replace("-", ""));

                    if (bHeaderRowWritten.Equals(false))
                    {
                        fOut.WriteLine("<Submission xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\" xsi:noNamespaceSchemaLocation=\"layout-topologie.xsd\">");
                        fOut.WriteLine("<T619>");
                        fOut.WriteLine("<sbmt_ref_id>");
                        fOut.WriteLine("00000001");
                        fOut.WriteLine("</sbmt_ref_id>");
                        fOut.WriteLine("<rpt_tcd>");
                        fOut.WriteLine("A");
                        fOut.WriteLine("</rpt_tcd>");
                        fOut.WriteLine("<trnmtr_nbr>");
                        fOut.WriteLine("MM555555");
                        fOut.WriteLine("</trnmtr_nbr>");

                        fOut.WriteLine("<trnmtr_tcd>");
                        fOut.WriteLine("1");
                        fOut.WriteLine("</trnmtr_tcd>");

                        fOut.WriteLine("<summ_cnt>");
                        fOut.WriteLine("000001");
                        fOut.WriteLine("</summ_cnt>");

                        fOut.WriteLine("<lang_cd>");
                        fOut.WriteLine("E");
                        fOut.WriteLine("</lang_cd>");

                        fOut.WriteLine("<TRNMTR_NM>");
                        fOut.WriteLine("<l1_nm>");
                        if (dtInput.Columns.Contains("PAYER"))
                            strPayerName = dtInput.Rows[i]["PAYER"].ToString().PadRight(30).Substring(0, 30).Trim();
                        else
                            strPayerName = dtInput.Rows[i]["PAYER NAME"].ToString().PadRight(30).Substring(0, 30).Trim();

                        if (dtInput.Columns.Contains("PAYER BUSINESS NUMBER"))
                            strPayerFEIN = dtInput.Rows[i]["PAYER BUSINESS NUMBER"].ToString().Trim();
                        else if (dtInput.Columns.Contains("PAYER FEIN"))
                            strPayerFEIN = dtInput.Rows[i]["PAYER FEIN"].ToString().PadRight(30).Substring(0, 30).Trim();
                        else
                            strPayerFEIN = dtInput.Rows[i]["BUSINESS NUMBER"].ToString().Trim();
                        fOut.WriteLine(strPayerName);
                        fOut.WriteLine("</l1_nm>");
                        fOut.WriteLine("</TRNMTR_NM>");

                        fOut.WriteLine("<TRNMTR_ADDR>");
                        fOut.WriteLine("<addr_l1_txt>");
                        fOut.WriteLine(dtInput.Rows[i]["PAYER ADDRESS"].ToString().Trim());
                        fOut.WriteLine("</addr_l1_txt>");

                        fOut.WriteLine("<addr_l2_txt>");
                        //            fOut.WriteLine("");
                        fOut.WriteLine("</addr_l2_txt>");

                        fOut.WriteLine("<cty_nm>");
                        fOut.WriteLine(dtInput.Rows[i]["PAYER CITY"].ToString().Trim());
                        fOut.WriteLine("</cty_nm>");
                        fOut.WriteLine("<prov_cd>");
                        fOut.WriteLine(dtInput.Rows[i]["PAYER STATE"].ToString().Trim());
                        fOut.WriteLine("</prov_cd>");
                        fOut.WriteLine("<cntry_cd>");
                        fOut.WriteLine(dtInput.Rows[i]["PAYER COUNTRY"].ToString().Trim());
                        fOut.WriteLine("</cntry_cd>");
                        fOut.WriteLine("<pstl_cd>");
                        fOut.WriteLine(dtInput.Rows[i]["PAYER ZIP CODE"].ToString().Trim());
                        fOut.WriteLine("</pstl_cd>");
                        fOut.WriteLine("</TRNMTR_ADDR>");
                        fOut.WriteLine("<CNTC>");
                        fOut.WriteLine("<cntc_nm>");
                        fOut.WriteLine(dtInput.Rows[i]["CONTACT NAME"].ToString().Trim());
                        fOut.WriteLine("</cntc_nm>");
                        fOut.WriteLine("<cntc_area_cd>");
                        fOut.WriteLine(dtInput.Rows[i]["CONTACT AREA CODE"].ToString().Trim());
                        fOut.WriteLine("</cntc_area_cd>");
                        fOut.WriteLine("<cntc_phn_nbr>");
                        fOut.WriteLine(dtInput.Rows[i]["CONTACT PHONE NUMBER"].ToString().Trim());
                        fOut.WriteLine("</cntc_phn_nbr>");
                        fOut.WriteLine("<cntc_extn_nbr>");
                        fOut.WriteLine(dtInput.Rows[i]["CONTACT EXTENSION"].ToString().Trim());
                        fOut.WriteLine("</cntc_extn_nbr>");
                        fOut.WriteLine("<cntc_email_area>");
                        fOut.WriteLine(dtInput.Rows[i]["CONTACT E-MAIL"].ToString().Trim());
                        fOut.WriteLine("</cntc_email_area>");
                        fOut.WriteLine("</CNTC>");
                        fOut.WriteLine("</T619>");
                        fOut.WriteLine("<Return>");
                        fOut.WriteLine("<T4A_NR>");
                        bHeaderRowWritten = true;
                    }
                    nRowsWritten++;
                    this.Text = "processing: " + i.ToString() + " of " + dtInput.Rows.Count.ToString();
                    fOut.WriteLine("<T4A_NRSlip>");
                    fOut.WriteLine("<RCPNT_NM>");
                    if ((dtInput.Columns.Contains("corp_name") && dtInput.Rows[i]["corp_name"].ToString().Trim().Length > 0))
                    {
                        strFullName = dtInput.Rows[i]["corp_name"].ToString().Replace("&", "").Replace("/", "").Replace("\\", "").Replace("-", "").Replace("'", "").PadRight(20).Substring(0, 20).Trim();
                        if (dtInput.Columns.Contains("corp_federal_id"))
                            strTPID = dtInput.Rows[i]["corp_federal_id"].ToString();
                        else if (dtInput.Columns.Contains("CORP_FEDERAL_ID"))
                            strTPID = dtInput.Rows[i]["CORP_FEDERAL_ID"].ToString();
                        else if (dtInput.Columns.Contains("CORP FEDERAL ID"))
                            strTPID = dtInput.Rows[i]["CORP FEDERAL ID"].ToString();
                        else if (dtInput.Columns.Contains("BOX 14"))
                            strTPID = dtInput.Rows[i]["BOX 14"].ToString();
                        else if (dtInput.Columns.Contains("US SSN/FEIN BOX 14"))
                            strTPID = dtInput.Rows[i]["US SSN/FEIN BOX 14"].ToString();
                        else
                            strTPID = "";
                        isLoanOut = true;

                    }
                    else if ((dtInput.Columns.Contains("CORP NAME") && dtInput.Rows[i]["CORP NAME"].ToString().Trim().Length > 0))
                    {
                        strFullName = dtInput.Rows[i]["CORP NAME"].ToString().Replace("&", "").Replace("/", "").Replace("\\", "").Replace("-", "").Replace("'", "").PadRight(20).Substring(0, 20).Trim();
                        if (dtInput.Columns.Contains("corp_federal_id"))
                            strTPID = dtInput.Rows[i]["corp_federal_id"].ToString();
                        else if (dtInput.Columns.Contains("CORP_FEDERAL_ID"))
                            strTPID = dtInput.Rows[i]["CORP_FEDERAL_ID"].ToString();
                        else if (dtInput.Columns.Contains("CORP FEDERAL ID"))
                            strTPID = dtInput.Rows[i]["CORP FEDERAL ID"].ToString();
                        else if (dtInput.Columns.Contains("BOX 14"))
                            strTPID = dtInput.Rows[i]["BOX 14"].ToString();
                        else if (dtInput.Columns.Contains("US SSN/FEIN BOX 14"))
                            strTPID = dtInput.Rows[i]["US SSN/FEIN BOX 14"].ToString();
                        else
                            strTPID = "";
                        isLoanOut = true;
                    }
                    else if (dtInput.Columns.Contains("RECIPIENT NAME BOX"))
                    {
//                        fOut.WriteLine(dtInput.Rows[i]["RECIPIENT NAME BOX"].ToString().Replace("&", "").Replace("/", "").Replace("\\", "").Replace("-", "").Replace("'", "").PadRight(20).Substring(0, 20).Trim());
                        strFullName = dtInput.Rows[i]["RECIPIENT NAME BOX"].ToString().Replace("&", "").Replace("/", "").Replace("\\", "").Replace("-", "").Replace("'", "").PadRight(20).Substring(0, 20).Trim();
                        if (dtInput.Columns.Contains("BOX 14"))
                            strTPID = dtInput.Rows[i]["BOX 14"].ToString();
                        else if (dtInput.Columns.Contains("US SSN/FEIN BOX 14"))
                            strTPID = dtInput.Rows[i]["US SSN/FEIN BOX 14"].ToString();
                        else
                            strTPID = "";
                        isLoanOut = false;
                    }
                    else
                    {
//                        fOut.WriteLine(dtInput.Rows[i]["EMPLOYEE NAME"].ToString().Replace("&", "").Replace("/", "").Replace("\\", "").Replace("-", "").Replace("'", "").PadRight(20).Substring(0, 20).Trim());
                        strFullName = dtInput.Rows[i]["EMPLOYEE NAME"].ToString().Replace("&", "").Replace("/", "").Replace("\\", "").Replace("-", "").Replace("'", "").PadRight(20).Substring(0, 20).Trim();
                        if (dtInput.Columns.Contains("BOX 14"))
                            strTPID = dtInput.Rows[i]["BOX 14"].ToString();
                        else if (dtInput.Columns.Contains("US SSN/FEIN BOX 14"))
                            strTPID = dtInput.Rows[i]["US SSN/FEIN BOX 14"].ToString();
                        else
                            strTPID = "";
                        isLoanOut = false;
                    }

                    fOut.WriteLine("<snm>");
                    if (isLoanOut.Equals(false))
                    {
                        strFirstName = strFullName.Substring(0, strFullName.IndexOf(" ")).Trim().PadRight(12).Substring(0, 12).Trim();
                        strLastName = strFullName.Substring(strFullName.LastIndexOf(" ")).Trim().PadRight(20).Substring(0, 20).Trim();
                    }
                    else
                    {
                        strFirstName = String.Empty;
                        strLastName = String.Empty;
                    }
                    strMiddleInitial = String.Empty;

                    if (isLoanOut.Equals(true))
                        fOut.WriteLine(strFullName.PadRight(20).Substring(0, 20).Trim());
                    else
                    {
                        fOut.WriteLine(strLastName);
                    }
                    fOut.WriteLine("</snm>");

                    if (isLoanOut.Equals(false))
                    {
                        fOut.WriteLine("<gvn_nm>");
                        fOut.WriteLine(strFirstName);
                        fOut.WriteLine("</gvn_nm>");
                    }
                    if (false)
                    { // no middle initial in the import file so don't use
                        fOut.WriteLine("<init>");
                        fOut.WriteLine(" ");
                        fOut.WriteLine("</init>");
                    }
                    fOut.WriteLine("</RCPNT_NM>");
                    if (false)
                    {// not using this so comment out
                        fOut.WriteLine("<ENTPRS_NM>");
                        fOut.WriteLine("<l1_nm>");
                        fOut.WriteLine(" ");
                        fOut.WriteLine("</l1_nm>");
                        fOut.WriteLine("<l2_nm>");
                        fOut.WriteLine(" ");
                        fOut.WriteLine("</l2_nm>");
                        fOut.WriteLine("</ENTPRS_NM>");
                    }

                    fOut.WriteLine("<RCPNT_ADDR>");
                    if (dtInput.Columns.Contains("STREET"))
                        strAddress = dtInput.Rows[i]["STREET"].ToString();
                    else
                        strAddress = dtInput.Rows[i]["ADDRESS BOX LN1"].ToString();
                    strAddress = strAddress.Replace("&", "").Replace("/", "").Replace("\\", "").Replace("-", "").Replace("'", "");
                    if (strAddress.PadRight(30).Substring(0, 30).Trim().Length > 0)
                    {

                        fOut.WriteLine("<addr_l1_txt>");
                        fOut.WriteLine(strAddress.ToString().Replace("&", "").Replace("/", "").Replace("\\", "").Replace("-", "").Replace("'", "").PadRight(30).Substring(0, 30).Trim());
                        fOut.WriteLine("</addr_l1_txt>");
                    }
                    if (false)
                    {
                        fOut.WriteLine("<addr_l2_txt>");
                        fOut.WriteLine("ADDRESS BOX LN2");
                        fOut.WriteLine("</addr_l2_txt>");
                    }

                    if (dtInput.Columns.Contains("CITY"))
                        strAddress = dtInput.Rows[i]["CITY"].ToString();
                    else
                        strAddress = dtInput.Rows[i]["ADDRESS BOX LN2"].ToString();
                    strAddress = strAddress.ToString().PadRight(28).Substring(0, 28).Trim();
                    if (strAddress.Length > 0)
                    {
                        fOut.WriteLine("<cty_nm>");
                        fOut.WriteLine(strAddress.ToString().Replace("&", "").Replace("/", "").Replace("\\", "").Replace("-", "").Replace("'", "").PadRight(28).Substring(0, 28).Trim());
                        fOut.WriteLine("</cty_nm>");
                    }


                    if (dtInput.Columns.Contains("STATE"))
                        strAddress = dtInput.Rows[i]["STATE"].ToString();
                    else if (dtInput.Columns.Contains("PROVINCE"))
                        strAddress = dtInput.Rows[i]["PROVINCE"].ToString();
                    else
                        strAddress = dtInput.Rows[i]["ADDRESS BOX LN3"].ToString();

                    strAddress = strAddress.ToString().PadRight(2).Substring(0, 2).Trim();

                    if (strAddress.Length > 0)
                    {
                        fOut.WriteLine("<ste_cd>");
                        fOut.WriteLine(strAddress.ToString().PadRight(2).Substring(0, 2).Trim());
                        fOut.WriteLine("</ste_cd>");
                    }

                    if (dtInput.Columns.Contains("COUNTRY"))
                        strAddress = dtInput.Rows[i]["COUNTRY"].ToString();
                    else
                        strAddress = dtInput.Rows[i]["ADDRESS BOX LN5"].ToString();

                    strAddress = strAddress.ToString().PadRight(3).Substring(0, 3).Trim();
                    if (strAddress.Length > 0)
                    {
                        fOut.WriteLine("<cntry_cd>");
                        fOut.WriteLine(strAddress.ToString().PadRight(3).Substring(0, 3).Trim());
                        fOut.WriteLine("</cntry_cd>");
                    }



                    if (dtInput.Columns.Contains("ZIP"))
                        strAddress = dtInput.Rows[i]["ZIP"].ToString();
                    else if (dtInput.Columns.Contains("ZIP CODE"))
                        strAddress = dtInput.Rows[i]["ZIP CODE"].ToString();
                    else if (dtInput.Columns.Contains("POSTAL CODE"))
                        strAddress = dtInput.Rows[i]["POSTAL CODE"].ToString();
                    else
                        strAddress = dtInput.Rows[i]["ADDRESS BOX LN4"].ToString();

                    strAddress = strAddress.ToString().PadRight(10).Substring(0, 10).Trim();

                    if (strAddress.Length > 0)
                    {
                        fOut.WriteLine("<fgn_pstl_cd>");
                        fOut.WriteLine(strAddress.ToString().PadRight(10).Substring(0, 10).Trim());
                        fOut.WriteLine("</fgn_pstl_cd>");
                    }
                    fOut.WriteLine("</RCPNT_ADDR>");
                    fOut.WriteLine("<RCPNT_NBR>");


                    if (dtInput.Columns.Contains("BOX 12"))
                        strAddress = dtInput.Rows[i]["BOX 12"].ToString();
                    else if (dtInput.Columns.Contains("CANADA ITN BOX 12"))
                        strAddress = dtInput.Rows[i]["CANADA ITN BOX 12"].ToString();
                    else
                        strAddress = "";

                    fOut.WriteLine("<sin>");
                    if (strAddress.Trim().Length == 0)
                        fOut.WriteLine("000000000");
                    else
                        fOut.WriteLine(strAddress.ToString().Replace(" ", "").PadRight(9).Substring(0, 9).Trim());
                    fOut.WriteLine("</sin>");


                    strAddress = "";

                    fOut.WriteLine("<rcpnt_bn>");
                    if (strAddress.ToString().PadRight(15).Substring(0, 15).Trim().Length == 0)
                        fOut.WriteLine("000000000RP0000");
                    else
                        fOut.WriteLine(strAddress.ToString().PadRight(15).Substring(0, 15).Trim());
                    fOut.WriteLine("</rcpnt_bn>");




                    fOut.WriteLine("<fssn>");
                    if (strTPID.ToString().Replace("-", "").PadRight(20).Substring(0, 20).Trim().Length == 0)
                        fOut.WriteLine("00000000000000000000");
                    else
                    {
                        String ssn = strTPID.ToString().Trim().Replace("-", "");
                        int nlen = 9 - ssn.Length;
                        ssn = ssn.PadLeft(9, '0');
                        // fOut.WriteLine(dtInput.Rows[i]["US SSN/FEIN BOX 14"].ToString().PadRight(20).Substring(0, 20).Trim());
                        fOut.WriteLine(ssn.ToString().PadRight(20).Substring(0, 20).Trim());
                    }
                    fOut.WriteLine("</fssn>");
                    fOut.WriteLine("</RCPNT_NBR>");

                    fOut.WriteLine("<bn>");
                    if (dtInput.Columns.Contains("PAYER BUSINESS NUMBER"))
                        strAddress = dtInput.Rows[i]["PAYER BUSINESS NUMBER"].ToString().Replace(" ", "").PadRight(15).Substring(0, 15).Trim();
                    else if (dtInput.Columns.Contains("PAYER FEIN"))
                        strAddress = dtInput.Rows[i]["PAYER FEIN"].ToString().Replace(" ", "").PadRight(15).Substring(0, 15).Trim();
                    else if (dtInput.Columns.Contains("PAYER FEIN"))
                        strAddress = dtInput.Rows[i]["PAYER FEIN"].ToString().Replace(" ", "").PadRight(15).Substring(0, 15).Trim();
                    else
                        strAddress = "";
                    fOut.WriteLine(strAddress);
                    fOut.WriteLine("</bn>");

                    fOut.WriteLine("<T4A_NR_AMT>");
                    fOut.WriteLine("<itx_ddct_amt>");
                    if (dtInput.Columns.Contains("BOX22_ROUNDED"))
                        strAddress = "BOX22_ROUNDED";
                    else
                        strAddress = "AMOUNT WITHHELD CN$";
                    try
                    {
                        nIncomeTaxDeducted = Convert.ToDecimal(dtInput.Rows[i][strAddress].ToString());
                    }
                    catch (Exception exConvert)
                    {
                        System.Console.WriteLine("Error converting income tax deducted: {0}", exConvert.Message);
                        nIncomeTaxDeducted = 0;
                    }

                    fOut.WriteLine(nIncomeTaxDeducted.ToString("000000.00").PadLeft(9).Substring(0, 9).Trim());
                    nTotalIncomeTaxDeducted += nIncomeTaxDeducted;
                    fOut.WriteLine("</itx_ddct_amt>");



                    if (dtInput.Columns.Contains("BOX20"))
                        strAddress = "BOX20";
                    else
                        strAddress = "TRAVEL EXPENSES CN$";

                    fOut.WriteLine("<trvl_examt>");
                    try
                    {
                        nTravelExpense = Convert.ToDecimal(dtInput.Rows[i][strAddress].ToString());
                    }
                    catch (Exception exConvert)
                    {
                        System.Console.WriteLine("Error converting travel expense: {0}", exConvert.Message);
                        nTravelExpense = 0;
                    }
                    fOut.WriteLine(nTravelExpense.ToString("000000.00").PadLeft(9).Substring(0, 9).Trim());
                    nTotalTravelExpenses += nTravelExpense;
                    fOut.WriteLine("</trvl_examt>");


                    if (dtInput.Columns.Contains("BOX18_ROUNDED"))
                        strAddress = "BOX18_ROUNDED";
                    else
                        strAddress = "GROSS INCOME CN$";

                    fOut.WriteLine("<gro_incamt>");
                    try
                    {
                        string strTemp = dtInput.Rows[i][strAddress].ToString();
                        nGrossIncome = Convert.ToDecimal(strTemp);
                    }
                    catch (Exception exConvert)
                    {
                        System.Console.WriteLine("Error converting gross income: {0}", exConvert.Message);
                        nGrossIncome = 0;
                    }
                    fOut.WriteLine(nGrossIncome.ToString("00000000.00").PadLeft(11).Substring(0, 11).Trim());
                    nTotalGrossIncome += nGrossIncome;
                    fOut.WriteLine("</gro_incamt>");
                    fOut.WriteLine("</T4A_NR_AMT>");


                    if (dtInput.Columns.Contains("BOX 23"))
                        strAddress = "BOX 23";
                    else
                        strAddress = "RED AUTH BOX 23";

                    fOut.WriteLine("<redn_auth_cd>");
                    fOut.WriteLine(dtInput.Rows[i][strAddress].ToString().PadRight(1).Substring(0, 1).Trim());
                    fOut.WriteLine("</redn_auth_cd>");


                    if (dtInput.Columns.Contains("BOX 24"))
                        strAddress = "BOX 24";
                    else if (dtInput.Columns.Contains("BOX24"))
                        strAddress = "BOX24";
                    else if (dtInput.Columns.Contains("PROVINCE BOX 24"))
                        strAddress = "PROVINCE BOX 24";
                    else
                        strAddress = "CITY BOX 24";

                    
                    if (dtInput.Rows[i][strAddress].ToString().PadRight(28).Substring(0, 28).Trim().Length > 0)
                    {
                        fOut.WriteLine("<srvc_rndr_cty_nm>");
                        fOut.WriteLine(dtInput.Rows[i][strAddress].ToString().PadRight(28).Substring(0, 28).Trim());
                        fOut.WriteLine("</srvc_rndr_cty_nm>");
                    }

                    if (dtInput.Columns.Contains("BOX 24"))
                        strAddress = "BOX 24";
                    else if (dtInput.Columns.Contains("BOX24"))
                        strAddress = "BOX24";
                    else
                        strAddress = "PROVINCE BOX 24";

                    if (dtInput.Rows[i][strAddress].ToString().PadRight(2).Substring(0, 2).Trim().Length > 0)
                    {
                        fOut.WriteLine("<srvc_rndr_prov_cd>");
                        fOut.WriteLine(dtInput.Rows[i][strAddress].ToString().PadRight(2).Substring(0, 2).Trim());
                        fOut.WriteLine("</srvc_rndr_prov_cd>");
                    }

                    if (dtInput.Columns.Contains("BOX 26"))
                        strAddress = "BOX 26";
                    else
                        strAddress = "DAYS IN CANADA BOX 26";

                    if (dtInput.Rows[i][strAddress].ToString().PadRight(3).Substring(0, 3).Trim().Length > 0)
                    {
                        fOut.WriteLine("<rcpnt_pres_dy_cnt>");
                        fOut.WriteLine(dtInput.Rows[i][strAddress].ToString().PadRight(3).Substring(0, 3).Trim());
                        fOut.WriteLine("</rcpnt_pres_dy_cnt>");
                    }
                    if (false)
                    {
                        fOut.WriteLine("<pro_nm_txt>");
                        fOut.WriteLine(" ");
                        fOut.WriteLine("</pro_nm_txt>");
                    }
                    if (false)
                    {
                        fOut.WriteLine("<sic_cd>");
                        fOut.WriteLine(" ");
                        fOut.WriteLine("</sic_cd>");
                    }
                    fOut.WriteLine("<tx_cntry_cd>");

                    if (dtInput.Columns.Contains("BOX 27"))
                        strAddress = "BOX 27";
                    else
                        strAddress = "COUNTRY CODE BOX 27";

                    fOut.WriteLine(dtInput.Rows[i][strAddress].ToString().PadRight(3).Substring(0, 3).Trim());
                    fOut.WriteLine("</tx_cntry_cd>");
                    fOut.WriteLine("<nr_indst_tcd>");

                    if (dtInput.Columns.Contains("BOX 28"))
                        strAddress = "BOX 28";
                    else
                        strAddress = "INDUSTRY CODE BOX 28";

                    fOut.WriteLine(dtInput.Rows[i][strAddress].ToString().PadRight(2).Substring(0, 2).Trim());
                    fOut.WriteLine("</nr_indst_tcd>");
                    fOut.WriteLine("<rcpnt_tcd>");

                    if (dtInput.Columns.Contains("BOX 11"))
                        strAddress = "BOX 11";
                    else
                        strAddress = "RECIPIENT CODE BOX 11";

                    fOut.WriteLine(dtInput.Rows[i][strAddress].ToString().PadRight(1).Substring(0, 1).Trim());
                    fOut.WriteLine("</rcpnt_tcd>");

                    if (dtInput.Columns.Contains("rpt_tcd"))
                        strAddress = dtInput.Rows[i]["rpt_tcd"].ToString().PadRight(1).Substring(0, 1).Trim();
                    else
                        strAddress = "O";

                    fOut.WriteLine("<rpt_tcd>");
                    fOut.WriteLine(strAddress);
                    fOut.WriteLine("</rpt_tcd>");
                    fOut.WriteLine("</T4A_NRSlip>");
                /*              }
                              catch (Exception ex99)
                              {
                                  if (dtInput.Columns.Contains("RECIPIENT NAME BOX"))
                                      System.Console.WriteLine("Exception caught @ row {0}: {1}", i, dtInput.Rows[i]["RECIPIENT NAME BOX"]);
                                  else
                                      System.Console.WriteLine("Exception caught @ row {0}: {1}", i, dtInput.Rows[i]["EMPLOYEE NAME"]);
                                  System.Console.WriteLine(ex99.Message);
                                  System.Console.WriteLine(ex99.Source);
                                  System.Console.WriteLine(ex99.StackTrace);
                              }
                 */ 
            }
            // ------- end loop
            System.Console.WriteLine("rows written:  {0}\n", nRowsWritten);

            fOut.WriteLine("<T4A_NRSummary>");
            fOut.WriteLine("<bn>");
            fOut.WriteLine(strPayerFEIN.Replace(" ", "").PadRight(15).Substring(0, 15).Trim());
            fOut.WriteLine("</bn>");
            fOut.WriteLine("<PAYR_NM>");
            fOut.WriteLine("<l1_nm>");
            fOut.WriteLine(strPayerName.PadRight(30).Substring(0, 30).Trim());
            fOut.WriteLine("</l1_nm>");
            if (false)
            {
                fOut.WriteLine("<l2_nm>");
                fOut.WriteLine("   ");
                fOut.WriteLine("</l2_nm>");
            }
            if (false)
            {
                fOut.WriteLine("<l3_nm>");
                fOut.WriteLine("   ");
                fOut.WriteLine("</l3_nm>");
            }
            fOut.WriteLine("</PAYR_NM>");

            fOut.WriteLine("<PAYR_ADDR>");
            fOut.WriteLine("<addr_l1_txt>");
            fOut.WriteLine(dtInput.Rows[1]["PAYER ADDRESS"].ToString().PadRight(30).Substring(0, 30).Trim());
            fOut.WriteLine("</addr_l1_txt>");

            fOut.WriteLine("<addr_l2_txt>");
            fOut.WriteLine("");
            fOut.WriteLine("</addr_l2_txt>");

            fOut.WriteLine("<cty_nm>");
            fOut.WriteLine(dtInput.Rows[1]["PAYER CITY"].ToString().PadRight(28).Substring(0, 28).Trim());
            fOut.WriteLine("</cty_nm>");
            fOut.WriteLine("<prov_cd>");
            fOut.WriteLine(dtInput.Rows[1]["PAYER STATE"].ToString().Substring(0, 2).Trim());
            fOut.WriteLine("</prov_cd>");
            fOut.WriteLine("<cntry_cd>");
            fOut.WriteLine(dtInput.Rows[1]["PAYER COUNTRY"].ToString().Substring(0, 3).Trim());
            fOut.WriteLine("</cntry_cd>");
            fOut.WriteLine("<pstl_cd>");
            fOut.WriteLine(dtInput.Rows[1]["PAYER ZIP CODE"].ToString().PadRight(10).Substring(0, 10).Trim());
            fOut.WriteLine("</pstl_cd>");
            fOut.WriteLine("</PAYR_ADDR>");


            fOut.WriteLine("<CNTC>");
            fOut.WriteLine("<cntc_nm>");
            fOut.WriteLine(dtInput.Rows[1]["CONTACT NAME"].ToString().PadRight(22).Substring(0, 22).Trim());
            fOut.WriteLine("</cntc_nm>");
            fOut.WriteLine("<cntc_area_cd>");
            fOut.WriteLine(dtInput.Rows[1]["CONTACT AREA CODE"].ToString().PadRight(3).Substring(0, 3).Trim());
            fOut.WriteLine("</cntc_area_cd>");
            fOut.WriteLine("<cntc_phn_nbr>");
            fOut.WriteLine(dtInput.Rows[1]["CONTACT PHONE NUMBER"].ToString().PadRight(8).Substring(0, 8).Trim());
            fOut.WriteLine("</cntc_phn_nbr>");
            fOut.WriteLine("<cntc_extn_nbr>");
            fOut.WriteLine(dtInput.Rows[1]["CONTACT EXTENSION"].ToString().PadRight(5).Substring(0, 5).Trim());
            fOut.WriteLine("</cntc_extn_nbr>");
            fOut.WriteLine("</CNTC>");


            fOut.WriteLine("<tx_yr>");
            fOut.WriteLine(dtInput.Rows[1]["TAX_YEAR"].ToString().PadRight(4).Substring(0, 4).Trim());
            fOut.WriteLine("</tx_yr>");
            fOut.WriteLine("<slp_cnt>");
            fOut.WriteLine(nRowsWritten.ToString().PadRight(7).Substring(0, 7).Trim());
            fOut.WriteLine("</slp_cnt>");


            if (false)
            {
                fOut.WriteLine("<PPRTR_SIN>");
                fOut.WriteLine("<pprtr_1_sin>");
                fOut.WriteLine("   ");
                fOut.WriteLine("</pprtr_1_sin>");
                //fOut.WriteLine("<pprtr_2_sin>");
                //fOut.WriteLine("   ");
                //fOut.WriteLine("</pprtr_2_sin>");
                fOut.WriteLine("</PPRTR_SIN>");
            }

            fOut.WriteLine("<rpt_tcd>");
            fOut.WriteLine("O");
            fOut.WriteLine("</rpt_tcd>");

            fOut.WriteLine("<T4A_NR_TAMT>");
            fOut.WriteLine("<tot_gro_incamt>");
            fOut.WriteLine(nTotalGrossIncome.ToString("00000000.00").Trim());
            fOut.WriteLine("</tot_gro_incamt>");
            fOut.WriteLine("<tot_itx_ddct_amt>");
            fOut.WriteLine(nTotalIncomeTaxDeducted.ToString("00000000.00").Trim());
            fOut.WriteLine("</tot_itx_ddct_amt>");
            fOut.WriteLine("<tot_trvl_examt>");
            fOut.WriteLine(nTotalTravelExpenses.ToString("00000000.00").Trim());
            fOut.WriteLine("</tot_trvl_examt>");
            fOut.WriteLine("</T4A_NR_TAMT>");
            fOut.WriteLine("</T4A_NRSummary>");
            fOut.WriteLine("</T4A_NR>");
            fOut.WriteLine("</Return>");
            fOut.WriteLine("</Submission>");
            fOut.Close();
            this.Text = "finished writing: " + dtInput.Rows.Count.ToString();
            fOut.Dispose();
        }

        private void btnLocalTaxFile_Click(object sender, EventArgs e)
        {
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection con = new System.Data.SqlClient.SqlConnection();
            con.ConnectionString = appSettings.conDBServer.Replace("{0}", cmbReadServerList.Text.ToString().Trim()).Replace("{1}", cmbReadDatabase.SelectedValue.ToString().Trim()); ;
            string strSProc = "SELECT * FROM vwW2LocalTaxInfo WHERE cyear=@cyear AND cltaxstate=@cltaxstate AND cltaxcd=@cltaxcd ORDER by clname, cfname, cssn ";

            string cState = tbxJobNo.Text.Trim();
            string cLocality = tbxTransNo.Text.Trim();
            string cYear = tbxExcelSpreadsheetToImport.Text.Trim();
            decimal nGross = 0, nLocalTaxes = 0, nLocalWages = 0, nMedicareWages = 0;

            con.Open();
            if (con.State == ConnectionState.Open)
            {
                System.Data.SqlClient.SqlCommand cmdBatch = new System.Data.SqlClient.SqlCommand();
                cmdBatch.Connection = con;
                cmdBatch.CommandType = CommandType.Text;
                cmdBatch.CommandText = strSProc;
                cmdBatch.Parameters.Add("@cyear", SqlDbType.Char, 4).Direction = ParameterDirection.Input;
                cmdBatch.Parameters.Add("@cltaxstate", SqlDbType.Char, 2).Direction = ParameterDirection.Input;
                cmdBatch.Parameters.Add("@cltaxcd", SqlDbType.Char, 3).Direction = ParameterDirection.Input;

                cmdBatch.Parameters["@cyear"].Value = cYear;
                cmdBatch.Parameters["@cltaxstate"].Value = cState;
                cmdBatch.Parameters["@cltaxcd"].Value = cLocality;

                System.Data.SqlClient.SqlDataReader reader = cmdBatch.ExecuteReader();
                if (reader.HasRows)
                {
                    System.IO.TextWriter fOut = new System.IO.StreamWriter("c:\\" + tbxExcelSpreadsheetToImport.Text.Trim() + "-" + tbxJobNo.Text.Trim() + "-" + tbxTransNo.Text.Trim() + ".csv");
                    while (reader.Read())
                    {
                        System.Console.WriteLine(reader["cssn"].ToString().Replace("-", ""));
                        fOut.Write(reader["cssn"].ToString().Replace("-", "").Replace(",", "").PadRight(9).Substring(0, 9));
                        fOut.Write(",");
                        fOut.Write(reader["cyear"].ToString().Substring(2, 2).Substring(0, 2));
                        fOut.Write(",");
                        fOut.Write(reader["clname"].ToString().Replace("-", "").Replace(",", "").ToUpper().PadRight(11).Substring(0, 11));
                        fOut.Write(",");
                        fOut.Write(reader["cfname"].ToString().Replace("-", "").Replace(",", "").ToUpper().PadRight(9).Substring(0, 9));
                        fOut.Write(",");
                        fOut.Write(reader["cinitial"].ToString().Replace("-", "").Replace(",", "").Replace(".", "").ToUpper().PadRight(1).Substring(0, 1));
                        fOut.Write(",");
                        try
                        {
                            nGross = Convert.ToDecimal(reader["ngross"]);
                        }
                        catch (Exception ex1)
                        {
                            nGross = 0;
                        }
                        fOut.Write(nGross.ToString("000000000.00").Replace(".", ""));
                        fOut.Write(",");
                        try
                        {
                            nLocalTaxes = Convert.ToDecimal(reader["nlwt"]);
                        }
                        catch (Exception ex1)
                        {
                            nLocalTaxes = 0;
                        }
                        fOut.Write(nLocalTaxes.ToString("000000000.00").Replace(".", ""));
                        fOut.Write(",");
                        fOut.Write(reader["cfedid"].ToString().Replace("-", "").Replace(",", "").ToUpper().PadRight(9));
                        fOut.Write(",");

                        try
                        {
                            nLocalWages = Convert.ToDecimal(reader["nlwtgr"]);
                        }
                        catch (Exception ex1)
                        {
                            nLocalWages = 0;
                        }
                        fOut.Write(nLocalWages.ToString("000000000.00").Replace(".", ""));
                        fOut.Write(",");
                        try
                        {
                            nMedicareWages = Convert.ToDecimal(reader["nmedigr"]);
                        }
                        catch (Exception ex1)
                        {
                            nMedicareWages = 0;
                        }
                        fOut.Write(nMedicareWages.ToString("000000000.00").Replace(".", ""));
                        fOut.Write(",");
                        fOut.WriteLine(reader["czip"].ToString().Replace("-", "").Replace(",", "").ToUpper().PadRight(10).Substring(0, 10));
                    }
                    fOut.Close();
                }
                reader.Close();
            }
            con.Close();
        }

        private void button1_Click_1(object sender, EventArgs e)
        {
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection con = new System.Data.SqlClient.SqlConnection();
            con.ConnectionString = appSettings.conDBServer.Replace("{0}", cmbReadServerList.Text.ToString().Trim()).Replace("{1}", cmbReadDatabase.SelectedValue.ToString().Trim()); ;
            string strSProc = "SELECT * FROM vwW2LocalTaxInfo WHERE cyear=@cyear AND cltaxstate=@cltaxstate AND cltaxcd=@cltaxcd ORDER by clname, cfname, cssn ";

            string cState = tbxJobNo.Text.Trim();
            string cLocality = tbxTransNo.Text.Trim();
            string cYear = tbxExcelSpreadsheetToImport.Text.Trim();
            decimal nGross = 0, nLocalTaxes = 0, nLocalWages = 0, nMedicareWages = 0;

            con.Open();
            if (con.State == ConnectionState.Open)
            {
                System.Data.SqlClient.SqlCommand cmdBatch = new System.Data.SqlClient.SqlCommand();
                cmdBatch.Connection = con;
                cmdBatch.CommandType = CommandType.Text;
                cmdBatch.CommandText = strSProc;
                cmdBatch.Parameters.Add("@cyear", SqlDbType.Char, 4).Direction = ParameterDirection.Input;
                cmdBatch.Parameters.Add("@cltaxstate", SqlDbType.Char, 2).Direction = ParameterDirection.Input;
                cmdBatch.Parameters.Add("@cltaxcd", SqlDbType.Char, 3).Direction = ParameterDirection.Input;

                cmdBatch.Parameters["@cyear"].Value = cYear;
                cmdBatch.Parameters["@cltaxstate"].Value = cState;
                cmdBatch.Parameters["@cltaxcd"].Value = cLocality;

                System.Data.SqlClient.SqlDataReader reader = cmdBatch.ExecuteReader();
                if (reader.HasRows)
                {
                    System.IO.TextWriter fOut = new System.IO.StreamWriter("c:\\" + tbxExcelSpreadsheetToImport.Text.Trim() + "-" + tbxJobNo.Text.Trim() + "-" + tbxTransNo.Text.Trim() + ".csv");
                    fOut.Write("E,");
                    fOut.Write("10,");
                    fOut.Write("12,");
                    fOut.Write("362492285,");
                    fOut.Write("CAPS INC,");
                    fOut.Write("400 SKOKIE BLVD SUITE 460,");
                    fOut.Write("NORTHBROOK,");
                    fOut.Write("IL,");
                    fOut.Write("60062,");
                    fOut.Write(",");
                    fOut.WriteLine("06344");

                    while (reader.Read())
                    {
                        System.Console.WriteLine(reader["cssn"].ToString().Replace("-", ""));
                        fOut.Write(reader["cssn"].ToString().Replace("-", "").Replace(",", "").PadRight(9).Substring(0, 9));
                        fOut.Write(",");
                        fOut.Write(reader["clname"].ToString().Replace("-", "").Replace(",", "").ToUpper().Trim());
                        fOut.Write(" ");
                        fOut.Write(reader["cfname"].ToString().Replace("-", "").Replace(",", "").ToUpper().Trim());
                        fOut.Write(",");
                        fOut.Write(reader["caddr1"].ToString().Replace("-", "").Replace(",", "").ToUpper().Trim());
                        fOut.Write(",");
                        fOut.Write(reader["ccity"].ToString().Replace("-", "").Replace(",", "").ToUpper().Trim());
                        fOut.Write(",");
                        fOut.Write(reader["cstate"].ToString().Replace("-", "").Replace(",", "").ToUpper().Trim());
                        fOut.Write(",");
                        fOut.Write(reader["czip"].ToString().Replace("-", "").Replace(",", "").ToUpper().Trim());
                        fOut.Write(",");
                        fOut.Write("10");
                        fOut.Write(",");
                        fOut.Write("12");
                        fOut.Write(",");
                        try
                        {
                            nLocalWages = Convert.ToDecimal(reader["nlwtgr"]);
                        }
                        catch (Exception ex1)
                        {
                            nLocalWages = 0;
                        }

                        fOut.Write(nLocalWages.ToString("0.00"));
                        fOut.Write(",");

                        try
                        {
                            nLocalTaxes = Convert.ToDecimal(reader["nlwt"]);
                        }
                        catch (Exception ex1)
                        {
                            nLocalTaxes = 0;
                        }
                        fOut.Write(nLocalTaxes.ToString("0.00"));
                        fOut.Write(",");
                        fOut.WriteLine("");
                    }
                    fOut.Close();
                }
                reader.Close();
            }
            con.Close();
        }

        private void btnValidateTheJobTransaction_Click(object sender, EventArgs e)
        {
            if (tbxJobNo.Text.Trim().Length == 0)
            {
                tbxJobNo.Focus();
                MessageBox.Show("Please specify a Job# to check");
                return;
            }
            if (tbxTransNo.Text.Trim().Length == 0)
            {
                tbxTransNo.Focus();
                MessageBox.Show("Please specify a Transaction# to check");
                return;
            }
            try
            {
                /* ReportViewer.frmReport rpt = new ReportViewer.frmReport();
                rpt.Text = "Job / Transaction Exceptions";
                rpt.CrystalReportName = Application.StartupPath + "\\tjinterfaceexceptions.rpt";
                 */
                DataTable dtReport = new DataTable();
                CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
                System.Data.SqlClient.SqlConnection con = new System.Data.SqlClient.SqlConnection();
                con.ConnectionString = appSettings.conDBServer.Replace("{0}", cmbReadServerList.Text.ToString().Trim()).Replace("{1}", cmbReadDatabase.SelectedValue.ToString().Trim());
                con.Open();
                if (con.State == ConnectionState.Open)
                {
                    int nExceptionsFound = 0;
                    System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand(appSettings.JobTransactionExceptionCheckingSProc);
                    cmd.Connection = con;
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@cjobno", SqlDbType.VarChar);
                    cmd.Parameters.Add("@ctransno", SqlDbType.VarChar);
                    cmd.Parameters.Add("@ReturnValue", SqlDbType.Int).Direction = ParameterDirection.ReturnValue;
                    cmd.Parameters["@cjobno"].Value = tbxJobNo.Text.ToString().Trim();
                    cmd.Parameters["@ctransno"].Value = tbxTransNo.Text.ToString().Trim();
                    System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                    nExceptionsFound = Convert.ToInt32(cmd.Parameters["@ReturnValue"].Value);
                    dtReport.Load(reader);
                    // rpt.ResultTable = dtReport;
                    // rpt.Show();
                    // rpt.Visible = true;
                    // rpt.ShowReport();
                    reader.Close();
                }
                con.Close();
            }
            catch (Exception ex4)
            {
                MessageBox.Show("Error: " + ex4.Message);
            }
        }

        private void btnImportEmployeeList_Click(object sender, EventArgs e)
        {
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection con = new System.Data.SqlClient.SqlConnection();
            con.ConnectionString = appSettings.conDBServer.Replace("{0}", cmbReadServerList.Text.ToString().Trim()).Replace("{1}", cmbReadDatabase.SelectedValue.ToString().Trim()); ;
            string strSProc = "INSERT INTO zzz_employee_audit_list (cempno, cyear, ccustno, cunionno) SELECT @cempno, @cyear, @ccustno, @cunionno";

            con.Open();
            if (con.State == ConnectionState.Open)
            {
                System.Data.SqlClient.SqlCommand cmdBatch = new System.Data.SqlClient.SqlCommand();
                cmdBatch.Connection = con;
                cmdBatch.CommandType = CommandType.Text;
                cmdBatch.CommandText = strSProc;
                cmdBatch.Parameters.Add("@cempno", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                cmdBatch.Parameters.Add("@cyear", SqlDbType.Char, 4).Direction = ParameterDirection.Input;
                cmdBatch.Parameters.Add("@ccustno", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                cmdBatch.Parameters.Add("@cunionno", SqlDbType.Char, 10).Direction = ParameterDirection.Input;
                for (int i = 0; i < dtInput.Rows.Count; i++)
                {
                    this.Text = "Importing: " + i.ToString() + " of " + dtInput.Rows.Count.ToString();
                    cmdBatch.Parameters["@cempno"].Value = dtInput.Rows[i]["cempno"].ToString().Trim();
                    cmdBatch.Parameters["@cyear"].Value = dtInput.Rows[i]["cyear"].ToString().Trim();
                    cmdBatch.Parameters["@ccustno"].Value = dtInput.Rows[i]["ccustno"].ToString().Trim();
                    cmdBatch.Parameters["@cunionno"].Value = dtInput.Rows[i]["cunionno"].ToString().Trim();
                    cmdBatch.ExecuteNonQuery();
                }
            }
            con.Close();
        }

        private void btnPittsburgh_Click(object sender, EventArgs e)
        {
            decimal nCityEarnings, nCityTaxWithheld, nSchoolEarnings, nSchoolTaxWithheld, nNonPAEarnings, nNonPATaxWithheld, nTotalEarnings, nTotalTaxWithheld;
            StringBuilder strName;

            for (int i = 0; i < dtInput.Columns.Count; i++)
                System.Console.WriteLine("{0}=[{1}]\n", i, dtInput.Columns[i].ToString());
            System.Console.WriteLine(dtInput.Rows.Count);
            System.IO.TextWriter fOut = new System.IO.StreamWriter(tbxExcelSpreadsheetToImport.Text.Trim() + ".txt");
            fOut.Write("E ");
            fOut.Write(dtInput.Rows[0]["Employer Account #"].ToString().PadRight(30).Substring(0, 9));
            fOut.Write(dtInput.Rows[0]["EIN"].ToString().PadRight(30).Substring(0, 9));
            fOut.Write(dtInput.Rows[0]["Tax Year"].ToString().PadRight(30).Substring(0, 4));
            fOut.WriteLine(new String(' ', 203));
            for (int i = 0; i < dtInput.Rows.Count; i++)
            {
                this.Text = "Writing: " + i.ToString() + " of " + (dtInput.Rows.Count - 1).ToString();
                fOut.Write("W ");
                fOut.Write(dtInput.Rows[i]["SSN"].ToString().Trim().Replace("-", "").PadRight(30).Substring(0, 9));
                strName = new StringBuilder();
                strName.Append(dtInput.Rows[i]["First Name"].ToString().Trim());
                strName.Append(", ");
                strName.Append(dtInput.Rows[i]["Last Name"].ToString().Trim());
                strName.Append(" ");
                strName.Append(dtInput.Rows[i]["Middle Initial"].ToString().Trim());
                fOut.Write(strName.ToString().PadRight(40).Substring(0, 40));
                fOut.Write(dtInput.Rows[i]["Address 1"].ToString().Trim().PadRight(40).Substring(0, 40));
                fOut.Write(dtInput.Rows[i]["City"].ToString().Trim().PadRight(25).Substring(0, 25));
                fOut.Write(dtInput.Rows[i]["State"].ToString().Trim().PadRight(2).Substring(0, 2));
                fOut.Write(dtInput.Rows[i]["Zip"].ToString().Trim().PadRight(5).Substring(0, 5));


                // Pittsburg city earnings for Pittsburg city residents
                try
                {
                    nCityEarnings = Convert.ToDecimal(dtInput.Rows[i]["City Earnings"].ToString());
                }
                catch (Exception exConvert)
                {
                    System.Console.WriteLine("Error converting City Earnings: {0}", exConvert.Message);
                    nCityEarnings = 0;
                }

                try
                {
                    nCityTaxWithheld = Convert.ToDecimal(dtInput.Rows[i]["City Taxes"].ToString());
                }
                catch (Exception exConvert)
                {
                    System.Console.WriteLine("Error converting City Taxes: {0}", exConvert.Message);
                    nCityTaxWithheld = 0;
                }


                // Pittsburg school district earnings for Pittsburg city residents
                try
                {
                    nSchoolEarnings = Convert.ToDecimal(dtInput.Rows[i]["School District Earnings"].ToString());
                }
                catch (Exception exConvert)
                {
                    System.Console.WriteLine("Error converting School District Earnings: {0}", exConvert.Message);
                    nSchoolEarnings = 0;
                }


                try
                {
                    nSchoolTaxWithheld = Convert.ToDecimal(dtInput.Rows[i]["School District Taxes"].ToString());
                }
                catch (Exception exConvert)
                {
                    System.Console.WriteLine("Error converting School District Taxes: {0}", exConvert.Message);
                    nSchoolTaxWithheld = 0;
                }


                // Non resident earnings
                try
                {
                    nNonPAEarnings = Convert.ToDecimal(dtInput.Rows[i]["Non Resident Earnings"].ToString());
                }
                catch (Exception exConvert)
                {
                    System.Console.WriteLine("Error converting Non Resident Earnings: {0}", exConvert.Message);
                    nNonPAEarnings = 0;
                }


                try
                {
                    nNonPATaxWithheld = Convert.ToDecimal(dtInput.Rows[i]["Non Resident Taxes"].ToString());
                }
                catch (Exception exConvert)
                {
                    System.Console.WriteLine("Error converting Non Resident Taxes expense: {0}", exConvert.Message);
                    nNonPATaxWithheld = 0;
                }


                // Totals
                try
                {
                    nTotalEarnings = Convert.ToDecimal(dtInput.Rows[i]["Total Earnings"].ToString());
                }
                catch (Exception exConvert)
                {
                    System.Console.WriteLine("Error converting Total Earnings: {0}", exConvert.Message);
                    nTotalEarnings = 0;
                }


                try
                {
                    nTotalTaxWithheld = Convert.ToDecimal(dtInput.Rows[i]["Total Taxes"].ToString());
                }
                catch (Exception exConvert)
                {
                    System.Console.WriteLine("Error converting total taxes: {0}", exConvert.Message);
                    nTotalTaxWithheld = 0;
                }

                fOut.Write(nCityEarnings.ToString("0000000000.00"));
                fOut.Write(nCityTaxWithheld.ToString("0000000000.00"));
                fOut.Write(nSchoolEarnings.ToString("0000000000.00"));
                fOut.Write(nSchoolTaxWithheld.ToString("0000000000.00"));
                fOut.Write(nNonPAEarnings.ToString("0000000000.00"));
                fOut.Write(nNonPATaxWithheld.ToString("0000000000.00"));
                fOut.Write(nTotalEarnings.ToString("0000000000.00"));
                fOut.WriteLine(nTotalTaxWithheld.ToString("0000000000.00"));
            }
            fOut.Close();
        }


        private void tbxWorkZipCode_Leave(object sender, EventArgs e)
        {
            /*
            CVenueInterface vi = new CVenueInterface();
            vi.SourceDatabase = this.cmbCompanyList.Text;
            vi.SourceServer = this.cmbServerList.Text;
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            vi.SourceUserId = appSettings.SourceUserId;
            vi.SourcePassword = appSettings.SourcePassword;
            vi.WorkZip = this.tbxWorkZipCode.Text.Trim();
            DataTable dtWorkCity = vi.GetWorkCity();
            this.tbxWorkCity.Text = dtWorkCity.Rows[0]["ccity"].ToString();
            this.tbxWorkState.Text = dtWorkCity.Rows[0]["cstate"].ToString();
            */
            // this.tbxWorkCountry.Text = dtWorkCity.Rows[0]["ccountry"].ToString();
        }

        private void tbxWorkZipCode_TextChanged(object sender, EventArgs e)
        {

        }


        public void RoseQuarterStagehandsCSV(String strInputFile, Boolean bFirstRowHasHeaders)
        {
            try
            {
                String strOutputFile = strInputFile + ".tmp";
                if (File.Exists(strOutputFile))
                {
                    File.Delete(strOutputFile);
                }
                StreamWriter writer = new StreamWriter(strOutputFile);
                StreamReader reader = new StreamReader(strInputFile);
                while (reader.Peek() >= 0)
                {
                    String strBuffer = reader.ReadLine();
                    if (strBuffer.Substring(0, 17).Equals(",,,,,,,,,,,,,,,,,"))
                    {  // weekly payroll divider

                    }
                    else if (strBuffer.Substring(0, 8).Equals(",,,,,,,,"))
                    {   // file header record
                    }
                    else if (strBuffer.Substring(0, 4).Equals(",,,,"))
                    { //weekly totals record

                    }
                    else
                    { // detail record


                    }
                    writer.WriteLine(strBuffer);
                }
            }
            catch (Exception e)
            {
                Console.WriteLine("The process failed: {0}", e.ToString());
            }
        }



        public DataTable RoseQuarterStagehandsTimecardCSVReader(String strInputFile, Boolean bFirstRowHasHeaders)
        {
            DataTable dtOut = new DataTable();
            Microsoft.VisualBasic.FileIO.TextFieldParser afile = new Microsoft.VisualBasic.FileIO.TextFieldParser(strInputFile);
            string[] CurrentRecord = null;
            // this array will hold each line of data
            afile.TextFieldType = Microsoft.VisualBasic.FileIO.FieldType.Delimited;
            afile.Delimiters = new string[] { "," };
            afile.HasFieldsEnclosedInQuotes = true;

            // parse the actual file
            while (!afile.EndOfData)
            {
                try
                {
#if (DEBUG_PRINT_REGULAR)
                    System.Console.WriteLine("LineNumber for reading any records: {0}", afile.LineNumber);
#endif
                    CurrentRecord = afile.ReadFields();
                    if (CurrentRecord[0].ToString().Trim().Equals("Union #", StringComparison.CurrentCultureIgnoreCase))
                    {
                        // set column names in this routine
                        System.Console.WriteLine("\n\n{0} {1}\n\n", afile.LineNumber, CurrentRecord[0].ToString());
                        for (int k = 0; k < CurrentRecord.Length; k++)
                        {
                            String strFieldName = CurrentRecord[k].ToString().Trim().Replace("\n", " ").Replace("\r", " ");
                            if (dtOut.Columns.Count < k)
                            {
                                DataColumn dtNew = dtOut.Columns.Add(strFieldName, Type.GetType("System.String"));
                                dtNew.AllowDBNull = true;
                            }
                            else
                            {
                                dtOut.Columns[k].ColumnName = strFieldName;
                            }
                        }
                    }
                    else
                    {
                        if ((bFirstRowHasHeaders) && (afile.LineNumber == 2))
                        {
                            // read first row to create column names
                            for (int i = 0; i < CurrentRecord.Length; i++)
                            {
                                DataColumn dtNew = dtOut.Columns.Add(CurrentRecord[i], Type.GetType("System.String"));
                                dtNew.AllowDBNull = true;
                            }

                        }
                        else if (afile.LineNumber == 2)
                        {
                            for (int i = 1; i <= CurrentRecord.Length; i++)
                            {
                                DataColumn dtNew = dtOut.Columns.Add("column_" + i.ToString(), Type.GetType("System.String"));
                                dtNew.AllowDBNull = true;

                            }
                            DataRow drNew = dtOut.NewRow();
                            for (int i = 0; i < CurrentRecord.Length; i++)
                            {
                                drNew[i] = CurrentRecord[i];
                            }
                            dtOut.Rows.Add(drNew);
                            dtOut.AcceptChanges();
                        }
                        else
                        {
#if (DEBUG_PRINT_REGULAR)
                    System.Console.WriteLine("begin line number: {0}", afile.LineNumber);
                    for (int i = 0; i < CurrentRecord.Length; i++)
                    {
                        System.Console.Write(" {");
                        System.Console.Write(CurrentRecord[i]);
                        System.Console.Write("} ");

                    }
                    System.Console.WriteLine("end line number: {0}", afile.LineNumber);
#endif
                            DataRow drNew = dtOut.NewRow();
                            for (int i = 0; i < CurrentRecord.Length; i++)
                            {
                                drNew[i] = CurrentRecord[i].ToString().Trim().Replace("\r", "").Replace("\n", "");
                            }
                            dtOut.Rows.Add(drNew);
                            dtOut.AcceptChanges();

                        }
                    }
                }
                catch (Microsoft.VisualBasic.FileIO.MalformedLineException ex)
                {
                    System.Console.WriteLine("File Name:  {0}", strInputFile);
                    System.Console.WriteLine("MalformedLineException: {0}", ex.Message);
                    System.Console.WriteLine(afile.ErrorLine);
#if (DEBUG_BREAK_ON_EXCEPTIONS)
                    System.Diagnostics.Debugger.Break();
#endif
                }
            }
            //            dgvMain.DataSource = dtOut;
            if (!dtOut.Columns.Contains("record_type"))
            {
                DataColumn dcNew = dtOut.Columns.Add("record_type", Type.GetType("System.String"));
            }

            if ((dtOut.Columns.Contains("EEName")) && (dtOut.Columns.Contains("Union #")) && (dtOut.Columns.Contains("SSN")))
            {
                int nUnionNumberCheck = 0, nSSNCheck = 0, nEndDateCheck = 0, nEENameCheck = 0;
                String[] strPayFields = { "RATE 1", "REG HRS 001", "REG EARNS", "OT HRS 010", "OT EARNS", "DT HRS", "DT EARNS", "PREM PAY", "GROSS PAY" };

                for (int k = 0; k < dtOut.Rows.Count; k++)
                {
                    nUnionNumberCheck = dtOut.Rows[k]["Union #"].ToString().Trim().Length;
                    nSSNCheck = dtOut.Rows[k]["SSN"].ToString().Trim().Length;
                    nEndDateCheck = dtOut.Rows[k]["EndDate"].ToString().Trim().Length;
                    nEENameCheck = dtOut.Rows[k]["EEName"].ToString().Trim().Length;
                    if ((nUnionNumberCheck > 0) && (nSSNCheck > 0) && (nEndDateCheck > 0) & (nEENameCheck > 0))
                    {
                        // detail record except when this is supplying headers
                        if (dtOut.Rows[k]["Union #"].ToString().Trim().Equals("Union #", StringComparison.CurrentCultureIgnoreCase))
                        {
                            dtOut.Rows[k]["record_type"] = "HEADER";
                        }
                        else
                        {
                            dtOut.Rows[k]["record_type"] = "DETAIL";
                            foreach (String strPayField in strPayFields)
                            {
                                dtOut.Rows[k][strPayField] = dtOut.Rows[k][strPayField].ToString().Trim().Replace("$-", "").Replace("$", "");
                                if (dtOut.Rows[k][strPayField].ToString().Trim().Length == 0) dtOut.Rows[k][strPayField] = "0";
                            }

                        }

                    }
                    else if ((nUnionNumberCheck == 0) && (nSSNCheck == 0) && (nEndDateCheck == 0) & (nEENameCheck > 0))
                    {
                        dtOut.Rows[k]["record_type"] = "SUBTOTAL";
                        foreach (String strPayField in strPayFields)
                        {
                            dtOut.Rows[k][strPayField] = dtOut.Rows[k][strPayField].ToString().Trim().Replace("$-", "").Replace("$", "");
                            if (dtOut.Rows[k][strPayField].ToString().Trim().Length == 0) dtOut.Rows[k][strPayField] = "0";
                        }

                    }
                    else if ((nUnionNumberCheck == 0) && (nSSNCheck == 0) && (nEndDateCheck == 0) & (nEENameCheck == 0))
                    {
                        dtOut.Rows[k]["record_type"] = "DIVIDER";
                    }
                    else
                    {
                        dtOut.Rows[k]["record_type"] = "FILE";
                    }


                }
                dtOut.AcceptChanges();
            }
            return (dtOut);
        }



        public DataTable ReadCSV(String strInputFile, String strFieldValue, int nColumnWithFieldValue, Boolean bImportColumnHeaderRow)
        {
            // check column data for column[nColumnWithFieldValue] when strFieldValue is found use these to obtain the column names
            Boolean bHeaderRowHasBeenSet = false, bImportThisRow = true;
            DataTable dtOut = new DataTable();



            Microsoft.VisualBasic.FileIO.TextFieldParser afile = new Microsoft.VisualBasic.FileIO.TextFieldParser(strInputFile);
            string[] CurrentRecord = null;
            // this array will hold each line of data
            afile.TextFieldType = Microsoft.VisualBasic.FileIO.FieldType.Delimited;
            afile.Delimiters = new string[] { "," };
            afile.HasFieldsEnclosedInQuotes = true;

            // parse the actual file
            while (!afile.EndOfData)
            {
                try
                {
#if (DEBUG_PRINT_REGULAR)
                    System.Console.WriteLine("LineNumber for reading any records: {0}", afile.LineNumber);
#endif
                    CurrentRecord = afile.ReadFields();
                    bImportThisRow = true;
                    if (bHeaderRowHasBeenSet.Equals(false))
                    {
                        if (CurrentRecord[nColumnWithFieldValue].ToString().Trim().Replace("\n", " ").Equals(strFieldValue))
                        {
                            for (int i = 0; i < CurrentRecord.Length; i++)
                            {
                                if (i <= dtOut.Columns.Count)
                                {
                                    String strFieldName = CurrentRecord[i].ToString().Trim().Replace("\n", " "); ;
                                    dtOut.Columns[i].ColumnName = (strFieldName.Length > 0) ? strFieldName : "column_" + i.ToString().Trim();
                                }
                                else
                                {
                                    DataColumn dtNew = dtOut.Columns.Add(CurrentRecord[i], Type.GetType("System.String"));
                                    dtNew.AllowDBNull = true;
                                }
                            }
                            bHeaderRowHasBeenSet = true;
                            bImportThisRow = bImportColumnHeaderRow;
                        }

                    }
                    if (bImportThisRow.Equals(true))
                    {
#if (DEBUG_PRINT_REGULAR)

                    System.Console.WriteLine("begin line number: {0}", afile.LineNumber);
                    for (int i = 0; i < CurrentRecord.Length; i++)
                    {
                        System.Console.Write(" {");
                        System.Console.Write(CurrentRecord[i]);
                        System.Console.Write("} ");

                    }
                    System.Console.WriteLine("end line number: {0}", afile.LineNumber);
                        
#endif
                        DataRow drNew = dtOut.NewRow();
                        for (int i = 0; i < CurrentRecord.Length; i++)
                        {
                            if (dtOut.Columns.Count <= i)
                            {
                                for (int j = dtOut.Columns.Count; j <= i; j++)
                                {
                                    DataColumn dcNew = dtOut.Columns.Add("column_" + j.ToString().Trim(), Type.GetType("System.String"));
                                    dcNew.AllowDBNull = true;
                                }
                            }
                            drNew[i] = CurrentRecord[i];
                        }
                        dtOut.Rows.Add(drNew);
                        dtOut.AcceptChanges();
                    }
                }
                catch (Microsoft.VisualBasic.FileIO.MalformedLineException ex)
                {
                    System.Console.WriteLine("File Name:  {0}", strInputFile);
                    System.Console.WriteLine("MalformedLineException: {0}", ex.Message);
                    System.Console.WriteLine(afile.ErrorLine);
#if (DEBUG_BREAK_ON_EXCEPTIONS)
                    System.Diagnostics.Debugger.Break();
#endif
                }
            }
            //            dgvMain.DataSource = dtOut;
            return (dtOut);
        }



        public DataTable ReadCSV(String strInputFile, int nRowWithHeaders)
        {
            DataTable dtOut = new DataTable();



            Microsoft.VisualBasic.FileIO.TextFieldParser afile = new Microsoft.VisualBasic.FileIO.TextFieldParser(strInputFile);
            string[] CurrentRecord = null;
            // this array will hold each line of data
            afile.TextFieldType = Microsoft.VisualBasic.FileIO.FieldType.Delimited;
            afile.Delimiters = new string[] { "," };
            afile.HasFieldsEnclosedInQuotes = true;

            // parse the actual file
            while (!afile.EndOfData)
            {
                try
                {
#if (DEBUG_PRINT_REGULAR)
                    System.Console.WriteLine("LineNumber for reading any records: {0}", afile.LineNumber);
#endif
                    CurrentRecord = afile.ReadFields();
                    if (afile.LineNumber == (nRowWithHeaders + 1))
                    {
                        // read first row to create column names
                        for (int i = 0; i < CurrentRecord.Length; i++)
                        {
                            if (i <= dtOut.Columns.Count)
                            {
                                String strFieldName = CurrentRecord[i].ToString().Trim().Replace("\n", " "); ;
                                dtOut.Columns[i].ColumnName = (strFieldName.Length > 0) ? strFieldName : "column_" + i.ToString().Trim();
                            }
                            else
                            {
                                DataColumn dtNew = dtOut.Columns.Add(CurrentRecord[i], Type.GetType("System.String"));
                                dtNew.AllowDBNull = true;
                            }
                        }

                    }
                    else
                    {
#if (DEBUG_PRINT_REGULAR)
                    System.Console.WriteLine("begin line number: {0}", afile.LineNumber);
                    for (int i = 0; i < CurrentRecord.Length; i++)
                    {
                        System.Console.Write(" {");
                        System.Console.Write(CurrentRecord[i]);
                        System.Console.Write("} ");

                    }
                    System.Console.WriteLine("end line number: {0}", afile.LineNumber);
#endif
                        DataRow drNew = dtOut.NewRow();
                        for (int i = 0; i < CurrentRecord.Length; i++)
                        {
                            if (dtOut.Columns.Count <= i)
                            {
                                for (int j = dtOut.Columns.Count; j <= i; j++)
                                {
                                    DataColumn dcNew = dtOut.Columns.Add("column_" + j.ToString().Trim(), Type.GetType("System.String"));
                                    dcNew.AllowDBNull = true;
                                }
                            }
                            drNew[i] = CurrentRecord[i];
                        }
                        dtOut.Rows.Add(drNew);
                        dtOut.AcceptChanges();

                    }
                }
                catch (Microsoft.VisualBasic.FileIO.MalformedLineException ex)
                {
                    System.Console.WriteLine("File Name:  {0}", strInputFile);
                    System.Console.WriteLine("MalformedLineException: {0}", ex.Message);
                    System.Console.WriteLine(afile.ErrorLine);
#if (DEBUG_BREAK_ON_EXCEPTIONS)
                    System.Diagnostics.Debugger.Break();
#endif
                }
            }
            //            dgvMain.DataSource = dtOut;
            return (dtOut);
        }


        public DataTable ReadCSV(String strInputFile, Boolean bFirstRowHasHeaders)
        {
            DataTable dtOut = new DataTable();
            String strSuffix = String.Empty;


            Microsoft.VisualBasic.FileIO.TextFieldParser afile = new Microsoft.VisualBasic.FileIO.TextFieldParser(strInputFile);
            string[] CurrentRecord = null;
            // this array will hold each line of data
            afile.TextFieldType = Microsoft.VisualBasic.FileIO.FieldType.Delimited;
            afile.Delimiters = new string[] { "," };
            afile.HasFieldsEnclosedInQuotes = true;

            // parse the actual file
            while (!afile.EndOfData)
            {
                try
                {
#if (DEBUG_PRINT_REGULAR)
                    System.Console.WriteLine("LineNumber for reading any records: {0}", afile.LineNumber);
#endif
                    CurrentRecord = afile.ReadFields();
                    if ((bFirstRowHasHeaders) && (afile.LineNumber == 2))
                    {
                        // read first row to create column names
                        for (int i = 0; i < CurrentRecord.Length; i++)
                        {
                            if (cvi.ColumnExists(dtOut, CurrentRecord[i].Trim()))
                            {
                                for (int j = 1; j < 1000; j++)
                                {
                                    strSuffix = j.ToString().Trim();
                                    if (!cvi.ColumnExists(dtOut, CurrentRecord[i].Trim() + strSuffix))
                                        break;
                                }
                            }
                            DataColumn dtNew = dtOut.Columns.Add(CurrentRecord[i].Trim()+strSuffix, Type.GetType("System.String"));
                            strSuffix = "";
                            dtNew.AllowDBNull = true;
                        }

                    }
                    else
                    {
#if (DEBUG_PRINT_REGULAR)
                    System.Console.WriteLine("begin line number: {0}", afile.LineNumber);
                    for (int i = 0; i < CurrentRecord.Length; i++)
                    {
                        System.Console.Write(" {");
                        System.Console.Write(CurrentRecord[i]);
                        System.Console.Write("} ");

                    }
                    System.Console.WriteLine("end line number: {0}", afile.LineNumber);
#endif
                        if (!CurrentRecord[0].Equals("CTL"))
                        {
                            DataRow drNew = dtOut.NewRow();
                            // for (int i = 0; i < CurrentRecord.Length; i++)
                            int nColumns = (dtOut.Columns.Count <= CurrentRecord.Length) ? dtOut.Columns.Count : CurrentRecord.Length;
                            for (int i = 0; i < nColumns; i++)
                            {
                                drNew[i] = CurrentRecord[i];
                            }
                            dtOut.Rows.Add(drNew);
                            dtOut.AcceptChanges();
                        }
                    }
                }
                catch (Microsoft.VisualBasic.FileIO.MalformedLineException ex)
                {
                    System.Console.WriteLine("File Name:  {0}", strInputFile);
                    System.Console.WriteLine("MalformedLineException: {0}", ex.Message);
                    System.Console.WriteLine(afile.ErrorLine);
#if (DEBUG_BREAK_ON_EXCEPTIONS)
                    System.Diagnostics.Debugger.Break();
#endif
                }
            }
            //            dgvMain.DataSource = dtOut;
            return (dtOut);
        }

        private void btnGetCapsPayContractList_Click(object sender, EventArgs e)
        {

        }

        private void btnGetCapsPayContracts_Click(object sender, EventArgs e)
        {
            //CVenueInterface vi = new CVenueInterface();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();

            // cvi.ReadDatabase = this.cmbCPDatabaseList.Text;
            // cvi.ReadServer = this.cmbCPServerList.Text;

            // cvi.ReadDatabase = appSettings.ReadDatabase;
            cvi.ReadDatabase = this.GetDatabase(this.cmbReadServerList.Text);
            // cvi.ReadServer = appSettings.ReadServer;
            cvi.ReadServer = this.GetDatabaseServer(this.cmbReadServerList.Text);


            //            Interface.Properties.Settings appSettings = new Interface.Properties.Settings();
            cvi.ReadUserId = appSettings.ReadUserId;
            cvi.ReadPassword = appSettings.ReadPassword;

            CVenueInterface.SearchOptions option = new CVenueInterface.SearchOptions();

            if (cmbClientNameSearchOptions.Text.Equals("Begins With"))
                option = CVenueInterface.SearchOptions.BEGINS_WITH;
            else if (cmbClientNameSearchOptions.Text.Equals("Ends With"))
                option = CVenueInterface.SearchOptions.ENDS_WITH;
            else if (cmbClientNameSearchOptions.Text.Equals("Contains"))
                option = CVenueInterface.SearchOptions.CONTAINS;
            else option = CVenueInterface.SearchOptions.EQUALS;

            dtContractList = cvi.GetContractList(cmbFieldToSearch.Text.Trim(), tbxSearchToken.Text.Trim(), option);
            cvi.ContractList = dtContractList.Copy();
            /*
                (tbxClientName.Text.Trim().Length == 0 ? null : tbxClientName.Text.Trim()),
                (tbxProjectName.Text.Trim().Length == 0 ? null : tbxProjectName.Text.Trim()),
                (tbxJobNo.Text.Trim().Length == 0 ? null : tbxJobNo.Text.Trim()), option
                );
             */
            dgvContractList.DataSource = dtContractList;


            this.tabControlMain.Focus();
            this.tabControlMain.SelectTab("tabContracts");

        }

        private void dgvContractList_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            cvi.ReadDatabase = this.GetDatabase(cmbReadServerList.Text);
            cvi.ReadServer = this.GetDatabaseServer(this.cmbReadServerList.Text);
            cvi.ReadUserId = appSettings.ReadUserId;
            cvi.ReadPassword = appSettings.ReadPassword;
            DataGridViewSelectedRowCollection rows = this.dgvContractList.SelectedRows;

            if (rows.Count > 0)
            {
                DataTable dtTest = (DataTable) this.dgvContractList.DataSource;
                if (dtTest.Columns.Contains("idClient"))
                    ClientId = rows[0].Cells["idClient"].Value.ToString();
                else
                    ClientId = rows[0].Cells["Client_Id"].Value.ToString();

                if (dtTest.Columns.Contains("idProject"))
                    ProjectId = rows[0].Cells["idProject"].Value.ToString();
                else
                    ProjectId = rows[0].Cells["Project_Id"].Value.ToString();

                try
                {
                    dtProjectList = cvi.GetProjectLocationsAll(Convert.ToInt32(ProjectId));
                    dgvProjectLocations.DataSource = dtProjectList;
                    cvi.ProjectList = dtProjectList.Copy();
                    this.tabControlMain.Focus();
                    this.tabControlMain.SelectTab("tabProjectLocations");
                }
                catch (Exception ex9)
                {
                    System.Console.WriteLine("{0}", ex9.Message.ToString());
                }
            }
        }

        private void dgvProjectLocations_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            if ((e.ColumnIndex > -1) && (e.RowIndex > -1))
            {
                // DataGridViewCell cell = dgvProjectLocations[e.ColumnIndex, (e.RowIndex > -1) ? e.RowIndex : 0];
                DataGridViewCell cell = dgvProjectLocations[e.ColumnIndex, (e.RowIndex > -1) ? e.RowIndex : 0];
                DataTable dtLocations = (DataTable)dgvProjectLocations.DataSource;
                if (dtLocations.Columns.Contains("address_1"))
                    WorkStreet = dgvProjectLocations["address_1", e.RowIndex].Value.ToString().Trim();
                else
                    WorkStreet = dgvProjectLocations["Addr_Line_1", e.RowIndex].Value.ToString().Trim();
                WorkCity = dgvProjectLocations["city", e.RowIndex].Value.ToString().Trim();
                WorkState = dgvProjectLocations["state", e.RowIndex].Value.ToString().Trim();
                WorkZip = dgvProjectLocations["zip", e.RowIndex].Value.ToString().Trim();
                WorkCountry = dgvProjectLocations["country", e.RowIndex].Value.ToString().Trim();
                ProjectLocation = dgvProjectLocations["loc_code", e.RowIndex].Value.ToString().Trim();
            }
            else if ((e.RowIndex > -1))
            {
                // DataGridViewCell cell = dgvProjectLocations[e.ColumnIndex, (e.RowIndex > -1) ? e.RowIndex : 0];
                // DataGridViewCell cell = dgvProjectLocations[e.ColumnIndex, (e.RowIndex > -1) ? e.RowIndex : 0];
                DataTable dtLocations = (DataTable) dgvProjectLocations.DataSource;
                if (dtLocations.Columns.Contains("address_1"))
                    WorkStreet = dgvProjectLocations["address_1", e.RowIndex].Value.ToString().Trim();
                else
                    WorkStreet = dgvProjectLocations["Addr_Line_1", e.RowIndex].Value.ToString().Trim();
                WorkCity = dgvProjectLocations["city", e.RowIndex].Value.ToString().Trim();
                WorkState = dgvProjectLocations["state", e.RowIndex].Value.ToString().Trim();
                WorkZip = dgvProjectLocations["zip", e.RowIndex].Value.ToString().Trim();
                WorkCountry = dgvProjectLocations["country", e.RowIndex].Value.ToString().Trim();
                ProjectLocation = dgvProjectLocations["loc_code", e.RowIndex].Value.ToString().Trim();
                this.Text = ProjectLocation;
            }
        }

        private void btnPostFromTempToTJ_Click(object sender, EventArgs e)
        {

        }

        private void btnSendToCapsPayStagingTables_Click(object sender, EventArgs e)
        {
            /*
            CVenueInterface vi = new CVenueInterface();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            vi.WriteDatabase = appSettings.WriteDatabase;
            vi.WriteServer = appSettings.WriteServer;
            vi.WriteUserId = appSettings.WriteUserId;
            vi.WritePassword = appSettings.WritePassword;
            
            vi.FileName = tbxExcelSpreadsheetToImport.Text.ToString().Trim();
            vi.ReadDatabase = this.cmbCPDatabaseList.Text;
            vi.ReadServer = this.cmbCPServerList.Text;
            vi.ReadUserId = appSettings.ReadUserId;
            vi.ReadPassword = appSettings.ReadPassword;
            vi.ClientId = ClientId;
            vi.ClientName = ClientName;
            vi.ProjectName = ProjectName;
            vi.ProjectId = ProjectId;
            vi.ContractName = ContractName;
            vi.ContractId = ContractId;
            vi.WorkStreet = WorkStreet;
            vi.WorkCity = WorkCity;
            vi.WorkState = WorkState;
            vi.WorkZip = WorkZip;
            vi.WorkCountry = WorkCountry;
            vi.TimeCards = (DataTable) dgvTransactionData.DataSource;
            // vi.GetProjectsInTimecards();

            if (vi.WriteServer.Equals("colomysql-prod"))
            {
                vi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLProduction;
            }
            else
            {
                vi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLTest;
            }

            vi.Description = "Employee Upload";
            vi.InputTable = (DataTable)dgvEmployees.DataSource;
            vi.UploadEmployeeInfoCapsPayFormat((DataTable)dgvEmployees.DataSource);
            vi.CapsPayInvokeImporter();
            String strEmployeeUploadStatus = vi.Status;
            MessageBox.Show("Employees: " + strEmployeeUploadStatus);

             * 
             */
            //LoadInterfaceUploadSettings();
            if (cvi.InvalidEmployeeList.Length > 0)
            {
                StringBuilder strInvalidEmployees = new StringBuilder();
                foreach (String strItem in cvi.InvalidEmployeeList)
                {
                    strInvalidEmployees.AppendLine(strItem);
                }
                MessageBox.Show(strInvalidEmployees.ToString(), "File Not Imported");
            }
            else
            {
                this.Text = "starting timecard transfer to CapsPay...";
                //            if (!cvi.InputFormat.Trim().ToUpper().Equals("BLUEPRINT"))
                //            {
                if (cmbInputFormat.SelectedIndex > -1)
                {
                    cvi.InputFormat = dtIncomingInterfaceList.Rows[cmbInputFormat.SelectedIndex]["idIncoming_interface"].ToString();
                }
                cvi.Description = "Employee Upload";
                cvi.InputTable = (DataTable)this.dgvTransactionData.DataSource;
                String strEmployeeUploadStatus = String.Empty;


                // 2014-01-22: adding week_start_date and work_end_date functionality
                cvi.UseWeekStartDate = true;
                cvi.UseWorkEndDate = true;
                cvi.PayPeriod = this.cbxPayPeriod.Text.Trim();
                cvi.EmployeeList = (DataTable)dgvEmployees.DataSource;
                cvi.ParentStatusLabel = tsslReadDatabase;
                cvi.WriteDatabase = this.GetDatabase(this.cmbWriteServerList.Text);
                cvi.WriteServer = this.GetDatabaseServer(this.cmbWriteServerList.Text);
                CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
                cvi.WriteUserId = appSettings.WriteUserId;
                cvi.WritePassword = appSettings.WritePassword;


                // System.Console.WriteLine("employee list: {0} employees\n", cvi.EmployeeList.Rows.Count);

                switch (cvi.InputFormat.Trim().ToUpper())
                {
                    case "BLUEPRINT":
                        cvi.CapsPayInvokeImporter();
                        break;
                    case "EMPLOYEE":
                        string strEmployeeFormat = m_ImportFile.Trim().EndsWith("csv", StringComparison.InvariantCultureIgnoreCase) ? "csv" : "timecard";
                        cvi.ProjectLocation = this.ProjectLocation;
                        cvi.InputTable = (DataTable)dgvTransactionData.DataSource;
                        cvi.EmployeeList = (DataTable)dgvEmployees.DataSource;
                        cvi.UploadEmployeeInfoCapsPayFormatNoTimecards(cvi.InputTable, strEmployeeFormat);
                        // cvi.CapsPayInvokeImporter();
                        break;
                    case "BARRY":
                        cvi.ProjectLocation = this.ProjectLocation;
                        cvi.Description = "Employee Upload";
                        if (this.chkCreateEmployeeMasterFileUploadFromTimecard.Checked.Equals(true)) cvi.UploadEmployeeInfoCapsPayFormat(cvi.EmployeeList);
                        strEmployeeUploadStatus = cvi.Status;
                        cvi.Description = "Timecard Upload";
                        cvi.InputTable = (DataTable)dgvTransactionData.DataSource;
                        // cvi.CreateTimecardUploadFialk(sender, e);
                        cvi.CapsPayInvokeImporter();
                        break;
                    case "LV-AEGL40-LLA":
                    case "LV-AEGL43-BBU":
                    case "LV-AEGL44-LVC":
                    case "LV-AEGL47-GVSB":
                    case "LV-AEGL50-SFR":
                    case "LV-AEGL50-SFW":
                    case "LV-AEGL54-MW":
                        //        dgvTesting.DataSource = cvi.GetClientProductionJobNumbersFromTimecards((DataTable)dgvTransactionData.DataSource);
                        //        DataTable dtTimecards = (DataTable)dgvTransactionData.DataSource;
                        //        System.Console.WriteLine("{0} {1} {2}", cmbInputFormat.SelectedIndex, dtIncomingInterfaceList.Rows[cmbInputFormat.SelectedIndex]["description"].ToString(), dtIncomingInterfaceList.Rows[cmbInputFormat.SelectedIndex]["idIncoming_interface"].ToString());
                        //        dtIncomingInterfaceColumnMapping = cvi.GetIncomingInterfaceColumnMapping(cvi.InputFormat);
                        //        DataTable dtMapped = cvi.RenameColumnHeaders((DataTable)dgvTransactionData.DataSource, dtIncomingInterfaceColumnMapping);
                        //        dtMapped = cvi.AddMissingColumnsToTimecards(dtMapped);
                        //        dtMapped = cvi.SetWorkDates(dtMapped);
                        //        dtMapped = cvi.SetBasicProjectContractValues(dtMapped);
                        //        dgvTestData.DataSource = dtMapped;
                        cvi.ProjectLocation = this.ProjectLocation;
                        cvi.UseWeekStartDate = false;
                        cvi.UseWorkEndDate = false;
                        System.Console.WriteLine("URL: {0}\n", cvi.CapsPayImportInvokeURL);
                        if (this.chkCreateEmployeeMasterFileUploadFromTimecard.Checked.Equals(true)) cvi.UploadEmployeeInfoCapsPayFormat(cvi.EmployeeList);
                        strEmployeeUploadStatus = cvi.Status;
                        cvi.Description = "Timecard Upload";
                        cvi.InputTable = (DataTable)dgvTransactionData.DataSource;
                        cvi.CreateTimecardUploadVenue(sender, e);
                        cvi.CapsPayInvokeImporter();
                        break;
                    case "LV-RIPC01-ES":
                        cvi.ProjectLocation = this.ProjectLocation;
                        if (this.chkCreateEmployeeMasterFileUploadFromTimecard.Checked.Equals(true)) cvi.UploadEmployeeInfoCapsPayFormat(cvi.EmployeeList);
                        strEmployeeUploadStatus = cvi.Status;
                        cvi.Description = "Timecard Upload";
                        cvi.InputTable = (DataTable)dgvTransactionData.DataSource;
                        cvi.CreateTimecardUpload(sender, e);
                        cvi.CapsPayInvokeImporter();
                        break;
                    case "LV-RIPC01-SM":
                        cvi.UseWorkEndDate = true;
                        cvi.UseWeekStartDate = true;
                        cvi.ProjectLocation = this.ProjectLocation;
                        if (this.chkCreateEmployeeMasterFileUploadFromTimecard.Checked.Equals(true)) cvi.UploadEmployeeInfoCapsPayFormat(cvi.EmployeeList);
                        strEmployeeUploadStatus = cvi.Status;
                        cvi.Description = "Timecard Upload";
                        cvi.InputTable = (DataTable)dgvTransactionData.DataSource;
                        cvi.CreateTimecardUploadVenue(sender, e);
                        cvi.CapsPayInvokeImporter();
                        break;
                    case "WB-WARN23-AC":
                    case "WB-WARN23-OA":
                    case "WB-WARN23":
                        cvi.ProjectLocation = this.ProjectLocation;
                        if (this.chkCreateEmployeeMasterFileUploadFromTimecard.Checked.Equals(true)) cvi.UploadEmployeeInfoCapsPayFormat(cvi.EmployeeList);
                        strEmployeeUploadStatus = cvi.Status;
                        cvi.Description = "Timecard Upload";
                        cvi.InputTable = (DataTable)dgvTransactionData.DataSource;
                        cvi.CreateTimecardUploadByProjectId(sender, e);
                        break;
                    case "LV-RIPC02-SM":
                        cvi.ProjectLocation = this.ProjectLocation;
                        cvi.UseWorkEndDate = true;
                        cvi.UseWeekStartDate = true;
                        if (this.chkCreateEmployeeMasterFileUploadFromTimecard.Checked.Equals(true)) cvi.UploadEmployeeInfoCapsPayFormat(cvi.EmployeeList);
                        strEmployeeUploadStatus = cvi.Status;
                        cvi.Description = "Timecard Upload";
                        cvi.InputTable = (DataTable)dgvTransactionData.DataSource;
                        cvi.CreateTimecardUploadVenue(sender, e);
                        cvi.CapsPayInvokeImporter();
                        break;
                    case "MU-{STAFF}":
                    case "MU-{TOUR}":
                    case "MU-{TOUR}-HORIZONTAL":
                        cvi.ProjectLocation = this.ProjectLocation;
                        if (this.chkCreateEmployeeMasterFileUploadFromTimecard.Checked.Equals(true)) cvi.UploadEmployeeInfoCapsPayFormat(cvi.EmployeeList);
                        strEmployeeUploadStatus = cvi.Status;
                        cvi.Description = "Timecard Upload";
                        cvi.InputTable = (DataTable)dgvTransactionData.DataSource;
                        cvi.CreateTimecardUploadMusicTours(sender, e);
                        cvi.CapsPayInvokeImporter();
                        break;
                    default:
                        if (
                            (
                            cmbInputFormat.Text.Trim().Equals("Warner Brothers (Angel City)", StringComparison.InvariantCultureIgnoreCase)
                            ||
                            cmbInputFormat.Text.Trim().Equals("Warner Brothers (On-Air)", StringComparison.InvariantCultureIgnoreCase)
                            ))
                        {
                            cvi.ProjectLocation = this.ProjectLocation;
                            if (this.chkCreateEmployeeMasterFileUploadFromTimecard.Checked.Equals(true)) cvi.UploadEmployeeInfoCapsPayFormat(cvi.EmployeeList);
                            cvi.Description = "Timecard Upload";
                            cvi.CreateTimecardUploadByProjectId(sender, e);
                        }
                        else
                        {
                            cvi.ProjectLocation = this.ProjectLocation;
                            if (this.chkCreateEmployeeMasterFileUploadFromTimecard.Checked.Equals(true)) cvi.UploadEmployeeInfoCapsPayFormat(cvi.EmployeeList);
                            strEmployeeUploadStatus = cvi.Status;
                            cvi.Description = "Timecard Upload";
                            cvi.InputTable = (DataTable)dgvTransactionData.DataSource;
                            cvi.CreateTimecardUpload(sender, e);
                            cvi.CapsPayInvokeImporter();
                        };
                        break;
                }
                Queue<string> Batches = new Queue<string>();
                Batches = cvi.BatchesProcessed;
                String strErrors = "SELECT idinterface_batch, idbatch, status, msg FROM vi_interface_timecard ";
                String strQuery = "SELECT idinterface_batch, idbatch, status, msg FROM vi_interface_batch ";
                String strFilter = " WHERE idinterface_batch IN ( ";

                if (cvi.SchemaFormat.Equals("Column_Name_Id"))
                {
                    strErrors = "SELECT interface_batch_id, batch_id, status, msg FROM capspay.vi_interface_timecard ";
                    strQuery = "SELECT interface_batch_id, batch_id, status, msg FROM capspay.vi_interface_batch ";
                    strFilter = " WHERE interface_batch_id IN ( ";

                }

                foreach (string batch_number in Batches)
                {
                    Console.WriteLine(batch_number);
                    strFilter += batch_number.ToString();
                }
                strFilter += "); ";

                /*

                        q_BatchesProcessed.Enqueue("one");
                        q_BatchesProcessed.Enqueue("two");
                        q_BatchesProcessed.Enqueue("three");
                        q_BatchesProcessed.Enqueue("four");
                        q_BatchesProcessed.Enqueue("five");

                        // A queue can be enumerated without disturbing its contents. 
                        foreach( string batch_number in q_BatchesProcessed )
                        {
                            Console.WriteLine(batch_number);
                        }2
                */
                this.Text = "finished timecard transfer to CapsPay...";
                String strTimecardUploadStatus = cvi.Status;
                MessageBox.Show(strTimecardUploadStatus);
                cvi.ErrorLog.Clear();
                dgvContractList.ClearSelection();
                dgvProjectLocations.ClearSelection();
                cvi.ClientId = "";
                cvi.ProjectId = "";
            }
        }

        private void btnGetCapsPayContractList_Click_1(object sender, EventArgs e)
        {

        }

        private void cmdCustomerProductionNumbers_Click(object sender, EventArgs e)
        {
            LoadInterfaceUploadSettings();
            DataTable dtCustomerProductionNumbers = new DataTable();
            dtCustomerProductionNumbers = cvi.GetClientProductionJobNumberList(ClientId);
            cvi.ClientProductionJobNumbers = dtCustomerProductionNumbers.Copy();
        }

        private void cmbInputFormat_Click(object sender, EventArgs e)
        {
            if (cmbInputFormat.SelectedIndex > -1)
            {
                cvi.InputFormat = dtIncomingInterfaceList.Rows[cmbInputFormat.SelectedIndex]["idIncoming_interface"].ToString();
            }
        }

        private void dgvContractList_SelectionChanged(object sender, EventArgs e)
        {
            /*
            if (dgvContractList.CurrentCell != null)
            {
                if (this.dtContractList != null)
                {
                    if (this.dtContractList.Rows.Count > 0)
                    {
                        if (dgvContractList.CurrentCell.Selected.Equals(true))
                        {
                            System.Console.WriteLine("dgvContractList_SelectionChanged()");
                            DataGridViewCell cell = dgvContractList.CurrentCell;
                            this.ContractId = this.dtContractList.Rows[cell.RowIndex]["idContract"].ToString();
                            this.ContractName = this.dtContractList.Rows[cell.RowIndex]["contract_name"].ToString();
                            this.ClientId = this.dtContractList.Rows[cell.RowIndex]["idClient"].ToString();
                            this.ClientName = this.dtContractList.Rows[cell.RowIndex]["Client_Name"].ToString();
                            this.Text = this.ContractName + "(" + this.ContractId.ToString().Trim() + ")";
                            //DataGridViewCellEventArgs args = new DataGridViewCellEventArgs(cell.ColumnIndex, cell.RowIndex);
                            //dgvContractList_CellClick(sender, args);
                        }
                    }
                }
            }
             */
        }

        private void dgvContractList_CurrentCellChanged(object sender, EventArgs e)
        {
            if (dgvContractList.CurrentCell != null)
            {
                if (dgvContractList.CurrentCell.Selected.Equals(true))
                {
                    if (this.dtContractList != null)
                    {
                        System.Console.WriteLine("dgvContractList_CurrentCellChanged()");
                        /*
                        DataGridViewCell cell = dgvContractList.CurrentCell;
                        this.ContractId = this.dtContractList.Rows[cell.RowIndex]["idContract"].ToString();
                        this.ContractName = this.dtContractList.Rows[cell.RowIndex]["contract_name"].ToString();
                        this.ClientId = this.dtContractList.Rows[cell.RowIndex]["idClient"].ToString();
                        this.ClientName = this.dtContractList.Rows[cell.RowIndex]["Client_Name"].ToString();
                        */
                        if (dtContractList.Columns.Contains("idContract"))
                            this.ContractId = dgvContractList.CurrentRow.Cells["idContract"].Value.ToString();
                        else
                            this.ContractId = dgvContractList.CurrentRow.Cells["Contract_Id"].Value.ToString();
                        this.ContractName = dgvContractList.CurrentRow.Cells["contract_name"].Value.ToString();

                        if (dtContractList.Columns.Contains("idClient"))
                            this.ClientId = dgvContractList.CurrentRow.Cells["idClient"].Value.ToString();
                        else
                            this.ClientId = dgvContractList.CurrentRow.Cells["Client_Id"].Value.ToString();
                        this.ClientName = dgvContractList.CurrentRow.Cells["Client_Name"].Value.ToString();
                        try
                        {
                            if (dtContractList.Columns.Contains("idEor"))
                               this.idEor = Convert.ToInt32(dgvContractList.CurrentRow.Cells["idEor"].Value.ToString());
                            else
                                this.idEor = Convert.ToInt32(dgvContractList.CurrentRow.Cells["Eor_Id"].Value.ToString());
                        }
                        catch (Exception ex1)
                        {
                            this.idEor = 1;
                        }


                        this.Text = this.ClientName + ", " + this.ContractName + "(" + this.ContractId.ToString().Trim() + ")";
                    }
                }
                //DataGridViewCellEventArgs args = new DataGridViewCellEventArgs(cell.ColumnIndex, cell.RowIndex);
                //dgvContractList_CellClick(sender, args);
            }
        }


        private void disable_buttons()
        {
            DisableControls(this);
/*
            if (IsInGroup(Environment.UserName, "Information Technology"))
            {

            }
            else
            {

            }
 */ 
        }

        private void DisableControls(Control con)
        {
            foreach (Control c in con.Controls)
            {
                DisableControls(c);
            }
            con.Enabled = false;
        }

        private void EnableControls(Control con)
        {
            if (con != null)
            {
                con.Enabled = true;
                EnableControls(con.Parent);
            }
        }


        private void btnDomainMembership_Click(object sender, EventArgs e)
        {
            DisableControls(this);
            bool bFullAccess = IsInGroup(Environment.UserName, "Information Technology");
            if (bFullAccess == true)
            {
                EnableControls(this);
            }
            else
            {
                EnableControls(this);
            }

        }

        bool IsInGroup(string user, string group)
        {
            bool bFullAccess = false;
            System.Console.WriteLine(Environment.OSVersion);
            System.Console.WriteLine(Environment.OSVersion.Platform);
            System.Console.WriteLine(Environment.OSVersion.Version);
            System.Console.WriteLine(Environment.OSVersion.VersionString);
            /*
                    Microsoft Windows NT 5.1.2600 Service Pack 3
                    Win32NT
                    5.1.2600.196608
                    Microsoft Windows NT 5.1.2600 Service Pack 3
             */
            if (Environment.OSVersion.Version.ToString().Substring(0, 8).Equals("5.1.2600"))
            {
                switch (Environment.UserName)
                {
                    case "dlee":
                    case "dbilka":
                    case "mewingchow":
                    case "gbrower":
                        bFullAccess = true;
                        break;
                    default: 
                        bFullAccess = false;
                        break;
                }
            }
            else
            {
                using (var identity = new WindowsIdentity(user))
                {
                    var principal = new WindowsPrincipal(identity);
                    bFullAccess = principal.IsInRole(group);
                }
            }
            return (bFullAccess);
        }

        private void IFBarryFialk_FillMasterFileData()
        {
            /*
             string filterExp = "Status = 'Active'";
            string sortExp = "City";
            DataRow[] drarray;
            drarray = dataSet1.Customers.Select(filterExp, sortExp, DataViewRowState.CurrentRows);
            for (int i=0; i < drarray.Length; i++)
            {
               listBox1.Items.Add(drarray[i]["City"].ToString());
            }
             */
            DataTable dtNew = new DataTable();
            DataTable dtCostCodes = new DataTable();

            dt = (DataTable)dgvTransactionData.DataSource;
            CVenueInterface cvi = new CVenueInterface();
            // cvi.WriteDatabase = this.GetDatabase(this.cmbWriteDatabase.Text;
            cvi.WriteDatabase = this.GetDatabase(this.cmbWriteServerList.Text);
            cvi.WriteServer = this.GetDatabaseServer(this.cmbWriteServerList.Text);
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            cvi.WriteUserId = appSettings.WriteUserId;
            cvi.WritePassword = appSettings.WritePassword;
            DataTable dtBarryFialkContractTypes = cvi.GetBarryFialkContractTypes();
            dtOriginal = new DataTable();
            dtOriginal = dt.Copy();
            dtOriginal.TableName = "Timecards";
            dt = dtOriginal.Copy();
            for (int i = 0; i < dt.Rows.Count; i++)
            {
                String strEmployee = dt.Rows[i]["Employee"].ToString().Trim();
                if (String.IsNullOrEmpty(strEmployee))
                {
                    strEmployee = "";
                }
                int nEmployeeLength = strEmployee.Length;


                String strSSN = dt.Rows[i]["SS #"].ToString().Trim();
                if (String.IsNullOrEmpty(strSSN))
                {
                    strSSN = "";
                }
                int nSSNLength = strSSN.Length;


                String strDayTotal = dt.Rows[i]["day total"].ToString().Trim();
                if (String.IsNullOrEmpty(strDayTotal))
                {
                    strDayTotal = "";
                }
                int nDayTotalLength = strDayTotal.Length;


                String strWeekTotal = dt.Rows[i]["week total"].ToString().Trim();
                if (String.IsNullOrEmpty(strWeekTotal))
                {
                    strWeekTotal = "";
                }
                int nWeekTotalLength = strWeekTotal.Length;

                // dt.AcceptChanges();


                /*
                                if ((nEmployeeLength + nSSNLength + nDayTotalLength + nWeekTotalLength) <= 0)
                                {
                                    dt.Rows[i]["flag"] = "D";
                                    dt.Rows[i].Delete();
                                }
                                else
                                {
                                    if (strEmployee.ToUpper().StartsWith("TIER1"))
                                    {
                                        dt.Rows[i]["flag"] = "D";
                                        dt.Rows[i].Delete();
                                    }
                                    else if (strEmployee.ToUpper().StartsWith("TIER2"))
                                    {
                                        dt.Rows[i]["flag"] = "D";
                                        dt.Rows[i].Delete();
                                    }
                                    else if (strEmployee.ToUpper().StartsWith("TIER3"))
                                    {
                                        dt.Rows[i]["flag"] = "D";
                                        dt.Rows[i].Delete();
                                    }
                                    else if (strEmployee.ToUpper().StartsWith("TIER4"))
                                    {
                                        dt.Rows[i]["flag"] = "D";
                                        dt.Rows[i].Delete();
                                    }
                                    else if (strEmployee.ToUpper().StartsWith("TIER5"))
                                    {
                                        dt.Rows[i]["flag"] = "D";
                                        dt.Rows[i].Delete();
                                    }
                                    else if (strEmployee.ToUpper().StartsWith("TIER6"))
                                    {
                                        dt.Rows[i]["flag"] = "D";
                                        dt.Rows[i].Delete();
                                    }
                                    else if (strEmployee.ToUpper().StartsWith("TIER7"))
                                    {
                                        dt.Rows[i]["flag"] = "D";
                                        dt.Rows[i].Delete();
                                    }
                                    else if (strEmployee.ToUpper().StartsWith("TIER8"))
                                    {
                                        dt.Rows[i]["flag"] = "D";
                                        dt.Rows[i].Delete();
                                    }
                                    else if (strEmployee.ToUpper().StartsWith("TIER9"))
                                    {
                                        dt.Rows[i]["flag"] = "D";
                                        dt.Rows[i].Delete();
                                    }
                                    else
                                    {
                                        dt.Rows[i]["flag"] = "X";
                                        //System.Console.WriteLine("{0}{1}{2}{3}", strEmployee, strSSN, strDayTotal, strWeekTotal);
                                    }
                                }
                 */
            }
            dt.AcceptChanges();
            System.Console.WriteLine("rows after {0}", dt.Rows.Count);
            DataTable dtCleaned = dt.Copy();
            // dgvCleaned.DataSource = dtCleaned;

            String strEmployeeId = String.Empty;
            String strCostCode = String.Empty;
            String strOccupationCode = String.Empty;
            String strOccCodeOut = String.Empty, strWCClass = String.Empty, strUnionId = String.Empty;


            for (int i = 0; i < dt.Rows.Count; i++)
            {
                String strEmployee = dt.Rows[i]["Employee"].ToString().Trim();
                if (String.IsNullOrEmpty(strEmployee))
                {
                    strEmployee = "";
                }
                int nEmployeeLength = strEmployee.Length;


                String strSSN = dt.Rows[i]["SS #"].ToString().Trim();
                if (String.IsNullOrEmpty(strSSN))
                {
                    strSSN = "";
                }
                int nSSNLength = strSSN.Length;


                String strDayTotal = dt.Rows[i]["day total"].ToString().Trim();
                if (String.IsNullOrEmpty(strDayTotal))
                {
                    strDayTotal = "";
                }
                int nDayTotalLength = strDayTotal.Length;


                String strWeekTotal = dt.Rows[i]["week total"].ToString().Trim();
                if (String.IsNullOrEmpty(strWeekTotal))
                {
                    strWeekTotal = "";
                }
                int nWeekTotalLength = strWeekTotal.Length;

                String strInTime = dt.Rows[i]["in time"].ToString().Trim();
                String strOutTime = dt.Rows[i]["out time"].ToString().Trim();
                String strHrsworked = dt.Rows[i]["hrs worked"].ToString().Trim();
                String str8HrRate = dt.Rows[i]["8 hr rate"].ToString().Trim();
                String strOTRate = dt.Rows[i]["ot rate"].ToString().Trim();
                String strMPRate = dt.Rows[i]["mp rate"].ToString().Trim();
                String strTurnAround = dt.Rows[i]["trnaround"].ToString().Trim();

                if ((nEmployeeLength > 0) && (nSSNLength > 0))
                {
                    strEmployeeId = dt.Rows[i]["SS #"].ToString().Trim().Replace(" ", "");
                    dt.Rows[i]["SSN"] = strEmployeeId;
                }
                // if ((nEmployeeLength > 0) && (nSSNLength == 0) && (nDayTotalLength > 0) && (nWeekTotalLength > 0))
                if ((nEmployeeLength > 0) && (nSSNLength == 0) && (nDayTotalLength > 0))
                {
                    strCostCode = dt.Rows[i]["Employee"].ToString().Trim();
                    dt.Rows[i]["cost_code"] = strCostCode;
                    //dt.Rows[i]["occ_code_in"] = strOccupationCode;
                    dt.Rows[i]["SSN"] = strEmployeeId;
                }
                // if ((nEmployeeLength > 0) && (nSSNLength == 0) && (nDayTotalLength == 0) && (nWeekTotalLength == 0))
                if ((nEmployeeLength > 0) && (nSSNLength == 0) && (nDayTotalLength == 0))
                {
                    strOccupationCode = dt.Rows[i]["Employee"].ToString().Trim();
                    //dt.Rows[i]["occ_code_in"] = strOccupationCode;
                    // dt.Rows[i]["cost_code"] = strCostCode;
                    dt.Rows[i]["SSN"] = strEmployeeId;
                }


                //                cvi.GetCapsPayOccupationCodeMapped(dt.Rows[i]["occ_code_in"].ToString(), Convert.ToInt32(dt.Rows[i]["idContract"].ToString()), out strOccCodeOut, out strWCClass, out strUnionId);
                //                dt.Rows[i]["performance_type"] = strOccCodeOut;
                //                dt.Rows[i]["worker_comp_type"] = strWCClass;

                // 2013-11-13
                String strWorkStartDate = String.Empty;
                strWorkStartDate = dt.Rows[i]["Employee"].ToString().Trim();
                if (strWorkStartDate.Length < 6)
                {
                    DateTime dtWorkStartDate;
                    Boolean bResults = CVenueInterface.DateVariantToDateTime(strWorkStartDate, out dtWorkStartDate, out strWorkStartDate);
                }
                else
                {
                    strWorkStartDate = "20" + strWorkStartDate.Substring(4, 2) + "-" + strWorkStartDate.Substring(0, 2) + "-" + strWorkStartDate.Substring(2, 2);
                }
                // dt.Rows[i]["work_start_date"] = dtWorkStart.Value.ToString("MM/dd/yyyy");
                dt.Rows[i]["work_start_date"] = strWorkStartDate;



                dt.Rows[i]["union_id"] = strUnionId;


                //if ((nEmployeeLength > 0) && (nDayTotalLength > 0) && (nWeekTotalLength > 0))
                if ((nEmployeeLength > 0) && (nDayTotalLength > 0))
                {
                    System.Console.WriteLine("{0}) [{1}] [{2}] [{3}] [{4}]", i, strEmployee, strSSN, strDayTotal, strWeekTotal);
                    DataRow dr = dt.Rows[i];
                    dtNew.ImportRow(dr);
                    dtNew.AcceptChanges();
                    //                    j++;
                }
            }
            dt.AcceptChanges();




            DataTable dtEmployeeInfo = new DataTable();
            for (int i = 0; i < dtNew.Rows.Count; i++)
            {
                dtEmployeeInfo = cvi.GetEmployee(this.idEor, dtNew.Rows[i]["SSN"].ToString().Trim(), dtNew.Rows[i][strEmployeeId].ToString().Trim());
                if (dtEmployeeInfo.Rows.Count <= 0)
                {
                    dtNew.Rows[i]["employee_status"] = "Employee Not In EOR";
                }
                else
                {
                    dtNew.Rows[i]["employee_status"] = "Valid";
                    dtNew.Rows[i]["home_address_1"] = dtEmployeeInfo.Rows[0]["address_1"].ToString();
                    dtNew.Rows[i]["home_address_2"] = dtEmployeeInfo.Rows[0]["address_2"].ToString();
                    dtNew.Rows[i]["home_city"] = dtEmployeeInfo.Rows[0]["city"].ToString();
                    dtNew.Rows[i]["home_state"] = dtEmployeeInfo.Rows[0]["state"].ToString();
                    dtNew.Rows[i]["home_zip"] = dtEmployeeInfo.Rows[0]["zip"].ToString();
                    dtNew.Rows[i]["home_country"] = dtEmployeeInfo.Rows[0]["country"].ToString();
                }
            }


            /*
            for (int i = 0; i < dtNew.Rows.Count; i++)
            {
                String strOccCodeOut = String.Empty, strWCClass = String.Empty;
                cvi.GetCapsPayOccupationCodeMapped(dtNew.Rows[i]["occ_code_in"].ToString(), Convert.ToInt32(dtNew.Rows[i]["idContract"].ToString()), out strOccCodeOut, out strWCClass);
                dtNew.Rows[i]["performance_type"] = strOccCodeOut;
                dtNew.Rows[i]["worker_comp_type"] = strOccCodeOut;
            }
            dtNew.AcceptChanges();
            */
            //          System.Console.WriteLine("real rows after {0}", j);
            //dataGridView1.DataSource = dt;
            // 2013-11-14 16:50
            String idContract = String.Empty;
            for (int i = 0; i < dtNew.Rows.Count; i++)
            {
                string filterExp = "CapsPay_Cost_Code = '" + dtNew.Rows[i]["cost_code"].ToString().Trim() + "'";
                DataRow[] drResults;
                drResults = dtCostCodes.Select(filterExp);
                idContract = "0";
                if (drResults.Length > 0)
                {
                    dtNew.Rows[i]["project_zip"] = drResults[0]["Project Zip"].ToString().Trim();
                    String strTier = drResults[0]["Tier"].ToString().Trim();
                    filterExp = "Tier = '" + strTier + "' ";
                    drResults = dtBarryFialkContractTypes.Select(filterExp);
                    if (drResults.Length > 0)
                    {
                        idContract += drResults[0]["idContract"].ToString().Trim();
                        dtNew.Rows[i]["contract_name"] = drResults[0]["contract_name"].ToString().Trim();
                        dtNew.Rows[i]["am_contract_type"] = drResults[0]["am_contract_type"].ToString().Trim();
                    }

                    filterExp = "zip = '" + dtNew.Rows[i]["project_zip"] + "' ";
                    DataTable dtTemp1 = (DataTable)dgvProjectLocations.DataSource;
                    drResults = dtTemp1.Select(filterExp);
                    if (drResults.Length > 0)
                    {
                        dtNew.Rows[i]["project_state"] = drResults[0]["state"].ToString().Trim();
                    }
                }
                dtNew.Rows[i]["WorkState"] = dtNew.Rows[i]["project_state"];
                dtNew.Rows[i]["WorkCity"] = dtNew.Rows[i]["project_city"];
                dtNew.Rows[i]["WorkZip"] = dtNew.Rows[i]["project_zip"];
                dtNew.Rows[i]["idContract"] = Convert.ToInt32(idContract);
            }
            dtNew.AcceptChanges();

            for (int i = 0; i < dtNew.Rows.Count; i++)
            {
                cvi.GetCapsPayOccupationCodeMapped(dtNew.Rows[i]["occ_code_in"].ToString(), Convert.ToInt32(dtNew.Rows[i]["idContract"].ToString()), out strOccCodeOut, out strWCClass, out strUnionId);
                dtNew.Rows[i]["performance_type"] = strOccCodeOut;
                dtNew.Rows[i]["worker_comp_type"] = strWCClass;
                dtNew.Rows[i]["union_id"] = strUnionId;
            }
            dtNew.AcceptChanges();


            // ///////////////////////////////////////////////////////
            // 2013-11-14
            // Barry Fialk distinct occupation codes from import file
            // ///////////////////////////////////////////////////////
            // DataTable dtCostCodes = dtOriginal.DefaultView.ToTable("costcodes", true, "employee");
            //DataTable dtCostCodes = new DataTable();
            DataTable dtOccCodes = dtNew.Clone();
            //dtCostCodes.Columns.Add("cost_code", Type.GetType("System.String"));

            string filterOccCodes = "flag = '4'";
            DataRow[] drOccCodeResults;
            drOccCodeResults = dtNew.Select(filterOccCodes, "occ_code_in");
            if (drOccCodeResults.Length > 0)
            {
                for (int i = 0; i < drOccCodeResults.Length; i++)
                {
                    //dtCostCodes.ImportRow(drCostCodeResults[i]);
                    DataRow dr = drOccCodeResults[i];
                    //dtCostCodes.Rows.Add(drCostCodeResults[i]);
                    dtOccCodes.ImportRow(dr);
                }
                // var query = drCostCodeResults.Select(x => x.Field<int>("Value")).Distinct();

                // foreach (var value in query)
                // {
                //    Console.WriteLine(value);
                // }
            }

            for (int i = dtOccCodes.Columns.Count - 1; i > 0; i--)
            {
                if ((dtOccCodes.Columns[i].ColumnName.Equals("occ_code_in")) || (dtOccCodes.Columns[i].ColumnName.Equals("idContract")) || (dtOccCodes.Columns[i].ColumnName.Equals("performance_type")))
                    continue;
                else
                    dtOccCodes.Columns.RemoveAt(i);
            }

            dtOccCodes.Columns[0].ColumnName = "Contract ID";
            dtOccCodes.Columns.Add("Contract Description", Type.GetType("System.String"));
            dtOccCodes.Columns.Add("Excel Occ Code", Type.GetType("System.String"));
            dtOccCodes.Columns.Add("CapsPay_Occ_Code", Type.GetType("System.String"));
            for (int i = 0; i < dtOccCodes.Rows.Count; i++)
            {
                dtOccCodes.Rows[i]["Contract ID"] = dtOccCodes.Rows[i]["idContract"];
                dtOccCodes.Rows[i]["CapsPay_Occ_Code"] = dtOccCodes.Rows[i]["performance_type"];
                dtOccCodes.Rows[i]["Excel Occ Code"] = dtOccCodes.Rows[i]["occ_code_in"];

            }
            dtOccCodes.AcceptChanges();

            for (int i = dtOccCodes.Columns.Count - 1; i >= 0; i--)
            {
                if ((dtOccCodes.Columns[i].ColumnName.Equals("occ_code_in")) || (dtOccCodes.Columns[i].ColumnName.Equals("Contract ID")) || (dtOccCodes.Columns[i].ColumnName.Equals("performance_type")))
                {
                    dtOccCodes.Columns.RemoveAt(i);
                }
            }

            System.Console.WriteLine("all occ codes rows={0}", dtOccCodes.Rows.Count);
            DataTable distinctOccCodes = dtOccCodes.DefaultView.ToTable(true);
            // dgvOccCodes.DataSource = distinctOccCodes;
            // dgvCostCodes.DataSource = dtCostCodes;
            // 2013-11-15
            BarryPerftype bfpt = new BarryPerftype();
            bfpt.OccCodeInputTable = distinctOccCodes;
            bfpt.TheParentForm = this;
            bfpt.Show();













            /*
            dataGridView1.DataSource = dtNew;
            dataGridView1.BringToFront();
            dataGridView1.Show();
            btnImport.Enabled = true;
            txtStatus.Text = txtStatus.Text + "\r\nFile format check successful. Please click 'Import' button.";
             */
        }

        private void cmbInputFormat_DisplayMemberChanged(object sender, EventArgs e)
        {
            this.tsslReadServer.Text = cmbInputFormat.ValueMember.ToString();
        }

        private void cmbInputFormat_ValueMemberChanged(object sender, EventArgs e)
        {
            this.tsslReadServer.Text = cmbInputFormat.SelectedValue.ToString();
        }

        private void cmbInputFormat_DropDownClosed(object sender, EventArgs e)
        {

            this.tsslReadServer.Text = cmbInputFormat.Text.TrimEnd(); // cmbInputFormat.SelectedValue.ToString();
        }

        private void cmbWriteServerList_SelectedValueChanged(object sender, EventArgs e)
        {
            if (cmbWriteServerList.SelectedValue.Equals("TEST") || cmbWriteServerList.SelectedValue.Equals("TEST-02"))
                cmbWriteDatabase.Text = "caps_pay_payroll_TST";
            else if (cmbWriteServerList.SelectedValue.Equals("STAGE") || cmbWriteServerList.SelectedValue.Equals("STAGE-02"))
                cmbWriteDatabase.Text = "caps_pay_payroll_STG";
            else if (cmbWriteServerList.SelectedValue.Equals("DEV") || cmbWriteServerList.SelectedValue.Equals("DEV-02"))
                cmbWriteDatabase.Text = "caps_pay_payroll_DEV";
            else if (cmbWriteServerList.SelectedValue.Equals("PROD") || cmbWriteServerList.SelectedValue.Equals("PROD-02"))
                cmbWriteDatabase.Text = "caps_pay_payroll_PROD";
            else
                cmbWriteDatabase.Text = "";
            this.Text = cmbWriteServerList.SelectedValue.ToString();
            tsslWriteServer.Text = "write to: " + cmbWriteServerList.Text;
            tsslWriteDatabase.Text = GetDatabase(cmbWriteServerList.Text);
            cmbWriteDatabase.Text = tsslWriteDatabase.Text;
            cvi.WriteServer = this.GetDatabaseServer(cmbWriteServerList.Text);
            cvi.WriteDatabase = tsslWriteDatabase.Text;
            String[] dbList = this.GetDatabases(this.GetDatabaseServer(cmbWriteServerList.Text));
            cmbWriteDatabase.Items.Clear();
            foreach (String strDB in dbList)
            {
                cmbWriteDatabase.Items.Add(strDB);
            }
            String strDefaultDatabase = GetDatabase(this.GetDatabase(cmbWriteServerList.Text));
        }

        private void cmbReadServerList_SelectedValueChanged(object sender, EventArgs e)
        {
            this.Text = cmbReadServerList.SelectedText.ToString();
            
            tsslReadServer.Text = "read from: " + cmbReadServerList.Text;
            tsslReadDatabase.Text = GetDatabase(cmbReadServerList.Text);
            cmbReadDatabase.Text = tsslReadDatabase.Text;
            String[] dbList = this.GetDatabases(this.GetDatabaseServer(cmbReadServerList.Text));
            cmbReadDatabase.Items.Clear();
            cvi.ReadDatabase = GetDatabase(cmbReadServerList.Text);
            cvi.ReadServer = this.GetDatabaseServer(cmbReadServerList.Text);
            foreach (String strDB in dbList)
            {
                cmbReadDatabase.Items.Add(strDB);
            }
            LoadInterfaceUploadSettings();
            // dtCompanyList = new DataTable();
            // 2014-07-02
            // dtCompanyList = this.GetCompanyList();
            // if (dtCompanyList.Rows.Count > 0)
            // {
            //   cmbReadDatabase.DataSource = dtCompanyList;
            //   cmbReadDatabase.DisplayMember = "display";
            //   cmbReadDatabase.ValueMember = "server";
            // }
        }

        private void cmbWriteServerList_SelectedIndexChanged(object sender, EventArgs e)
        {

        }

        private void cmbReadServerList_SelectedIndexChanged(object sender, EventArgs e)
        {
            dtIncomingInterfaceList = cvi.GetIncomingInterfaceFormatsAvailableList();
            dgvIncomingInterfaceFormats.DataSource = dtIncomingInterfaceList;

            this.cmbInputFormat.DataSource = dtIncomingInterfaceList;
            this.cmbInputFormat.DisplayMember = "description";
            this.cmbInputFormat.ValueMember = "idIncoming_interface";
            this.cmbInputFormat.DropDownWidth = this.ComboBoxDropDownWidth(cmbInputFormat);
            this.cmbInputFormat.SelectedIndex = 0;
        }


        private int BarryFialkInterface()
//                            else if (dt.TableName == "int_barry1")
                            {
                                DataTable dtNew = new DataTable(); 


                                if (dt.Columns.Count < 11)
                                {
                                    this.toolStripStatusLabel1.Text = "\r\nFile data error.";
                                    MessageBox.Show("Excel is not well formed. The column count should match 11. The column count in selected excel is " + dt.Columns.Count, "ERROR");
                                    // excelValuesArray = null;
                                    return -1;
                                }
                                else
                                {
                                    CVenueInterface cvi = new CVenueInterface();
                                    // cvi.WriteDatabase = this.cmbCPDatabaseList.Text;
                                    cvi.WriteDatabase = this.cmbWriteDatabase.Text;
                                    // cvi.WriteServer = this.cmbCPServerList.Text;
                                    cvi.WriteServer = this.cmbWriteServerList.Text;
                                    CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
                                    cvi.WriteUserId = appSettings.WriteUserId;
                                    cvi.WritePassword = appSettings.WritePassword;

                                    // 2013-08-06: adding new columns to detail record
                                    dt.Columns.Add("scale_rate", Type.GetType("System.Int32"));
                                    dt.Columns.Add("nunits", Type.GetType("System.Decimal"));
                                    dt.Columns.Add("pay_period", Type.GetType("System.String"));
                                    dt.Columns.Add("idContract", Type.GetType("System.Int32"));
                                    dt.Columns.Add("idClient", Type.GetType("System.Int32"));
                                    dt.Columns.Add("Client_Name", Type.GetType("System.String"));
                                    dt.Columns.Add("idProject", Type.GetType("System.Int32"));
                                    dt.Columns.Add("contract_name", Type.GetType("System.String"));
                                    dt.Columns.Add("Proj_Name", Type.GetType("System.String"));
                                    // 2013-10-30: add union_id
                                    dt.Columns.Add("union_id", Type.GetType("System.String"));
                                    dt.Columns.Add("earnings_code", Type.GetType("System.String"));
                                    dt.Columns.Add("performance_type", Type.GetType("System.String"));
                                    dt.Columns.Add("worker_comp_type", Type.GetType("System.String"));
                                    dt.Columns.Add("Description", Type.GetType("System.String"));
                                    dt.Columns.Add("FileName", Type.GetType("System.String"));
                                    dt.Columns.Add("home_address_1", Type.GetType("System.String"));
                                    dt.Columns.Add("home_address_2", Type.GetType("System.String"));
                                    dt.Columns.Add("home_city", Type.GetType("System.String"));
                                    dt.Columns.Add("home_state", Type.GetType("System.String"));
                                    dt.Columns.Add("home_zip", Type.GetType("System.String"));
                                    dt.Columns.Add("home_country", Type.GetType("System.String"));
                                    dt.Columns.Add("project_city", Type.GetType("System.String"));
                                    dt.Columns.Add("project_state", Type.GetType("System.String"));
                                    dt.Columns.Add("project_zip", Type.GetType("System.String"));
                                    dt.Columns.Add("project_country", Type.GetType("System.String"));
                                    dt.Columns.Add("employee_status", Type.GetType("System.String"));
                                    dt.Columns.Add("project_location_status", Type.GetType("System.String"));
                                    dt.Columns.Add("occupation_status", Type.GetType("System.String"));

                                    // 2013-10-29: adding new columns to detail record
                                    dt.Columns.Add("WorkState", System.Type.GetType("System.String"));
                                    dt.Columns.Add("WorkCity", System.Type.GetType("System.String"));
                                    dt.Columns.Add("WorkZip", System.Type.GetType("System.String"));

                                    dt.Columns.Add("work_start_date", Type.GetType("System.String"));
                                    dt.Columns.Add("cost_code", Type.GetType("System.String"));
                                    dt.Columns.Add("first_name", Type.GetType("System.String"));
                                    dt.Columns.Add("last_name", Type.GetType("System.String"));
                                    dt.Columns.Add("middle_initial", Type.GetType("System.String"));
                                    dt.Columns.Add("employee_type", Type.GetType("System.String"));
                                    dt.Columns.Add("SSN", Type.GetType("System.String"));
                                    dt.Columns.Add("corp_name", Type.GetType("System.String"));
                                    dt.Columns.Add("corp_fed_id", Type.GetType("System.String"));
                                    dt.Columns.Add("phone1", Type.GetType("System.String"));
                                    dt.Columns.Add("gender", Type.GetType("System.String"));
                                    dt.Columns.Add("ethnicity", Type.GetType("System.String"));
                                    dt.Columns.Add("occ_code_in", Type.GetType("System.String"));
                                    dt.Columns.Add("flag", Type.GetType("System.String"));
                                    dt.Columns.Add("am_contract_type", Type.GetType("System.String"));

                                    DataGridViewSelectedRowCollection rows = this.dgvContractList.SelectedRows;
                                    

                                    String ClientId = rows[0].Cells["idClient"].Value.ToString();
                                    String ProjectId = rows[0].Cells["idProject"].Value.ToString();
                                    String ProjectName = rows[0].Cells["Proj_Name"].Value.ToString();
                                    String ClientName = rows[0].Cells["Client_Name"].Value.ToString();
                                    String ContractId = String.Empty;
                                    String ContractName = String.Empty;

                                    String strOccCode = String.Empty;
                                    String strWCTypeCode = String.Empty;
                                    String strWCClassCode = String.Empty;
                                    String ideor_loan_out_corp = String.Empty;
                                    if (rows[0].Cells["idContract"].Value != null)
                                        ContractId = rows[0].Cells["idContract"].Value.ToString();
                                    if (rows[0].Cells["Contract_Name"].Value != null)
                                        ContractName = rows[0].Cells["Contract_Name"].Value.ToString();

                                    DataGridViewSelectedRowCollection rLocations = this.dgvProjectLocations.SelectedRows;
                                    String strLocationStreet = String.Empty;
                                    String strLocationCity = String.Empty;
                                    String strLocationState = String.Empty;
                                    String strLocationZip = String.Empty;
                                    String strLocationCountry = String.Empty;
                                    String strLocationLocalTaxCode = String.Empty;
                                    String strLocationName = String.Empty;
                                    String strLocationCode = String.Empty;
                                    if (rLocations.Count > 0)
                                    {
                                        strLocationStreet = rLocations[0].Cells["address_1"].Value.ToString();
                                        strLocationCity = rLocations[0].Cells["city"].Value.ToString();
                                        strLocationState = rLocations[0].Cells["state"].Value.ToString();
                                        strLocationZip = rLocations[0].Cells["zip"].Value.ToString();
                                        strLocationCountry = rLocations[0].Cells["country"].Value.ToString();
                                        strLocationLocalTaxCode = rLocations[0].Cells["loc_local_tax_code"].Value.ToString();
                                        strLocationName = rLocations[0].Cells["loc_name"].Value.ToString();
                                        strLocationCode = rLocations[0].Cells["loc_code"].Value.ToString();
                                    }
                                    
                                    DataTable dtInitial = dt.Copy();
                                    dgvReviewInitial.DataSource = dtInitial;

                                    // 2013-10-28: remove empty rows
                                    System.Console.WriteLine("rows before {0}", dt.Rows.Count);

                                    dtNew = new DataTable();
                                    dtNew = dt.Clone();
                                    dtNew.TableName = "Timecards";


                                    for (int i = 0; i < dt.Rows.Count; i++)
                                    {
                                        //dt.Rows[i]["pay_period"] = this.comboBox4.Text.Trim();
                                        dt.Rows[i]["pay_period"] = "WK";
                                        dt.Rows[i]["idContract"] = ContractId;
                                        dt.Rows[i]["idClient"] = ClientId;
                                        dt.Rows[i]["Client_Name"] = ClientName;
                                        dt.Rows[i]["idProject"] = ProjectId;
                                        dt.Rows[i]["contract_name"] = ContractName;
                                        dt.Rows[i]["Proj_Name"] = ProjectName;
                                        dt.Rows[i]["earnings_code"] = "10";
                                        // dt.Rows[i]["earnings_code"] = strLocationStreet;
                                        dt.Rows[i]["project_city"] = strLocationCity;
                                        dt.Rows[i]["project_state"] = strLocationState;
                                        dt.Rows[i]["project_zip"] = strLocationZip;
                                        dt.Rows[i]["project_country"] = strLocationCountry;
                                        dt.Rows[i]["FileName"] = this.tbxExcelSpreadsheetToImport.Text.Trim();
                                        dt.Rows[i]["WorkCity"] = strLocationCity;
                                        dt.Rows[i]["WorkState"] = strLocationState;
                                        dt.Rows[i]["WorkZip"] = strLocationZip;

                                        // dt.Rows[i]["earnings_code"] = strLocationLocalTaxCode;
                                        // dt.Rows[i]["earnings_code"] = strLocationName;
                                        // dt.Rows[i]["earnings_code"] = strLocationCode;

                                    }
                                    dt.AcceptChanges();


                                    dtOriginal = new DataTable();
                                    dtOriginal = dt.Copy();
                                    dtOriginal.TableName = "Timecards";
                                    dgvRawData.DataSource = (DataTable)dtOriginal.Copy();
                                    String idContract = "0";
                                    DataTable dtFialkContracts = new DataTable();


                                    dtFialkContracts = cvi.GetBarryFialkContractTypes();
                                    for (int i = 0; i < dtOriginal.Rows.Count; i++)
                                    {
                                        Boolean bEmployee = false, bSSN = false, bDayTotal = false, bTier = false;
                                        int nRowId = 0;
                                        String strTier = dtOriginal.Rows[i]["Employee"].ToString().Trim();
                                        if (String.IsNullOrEmpty(strTier))
                                        {
                                            strTier = "         ";
                                        }
                                        else
                                        {
                                            bEmployee = true;
                                        }

                                        String strTierStub = strTier.PadRight(4).Substring(0, 4).ToUpper();
                                        if (strTierStub.Equals("TIER"))
                                        {
                                            bTier = true;
                                        }

                                        String strSSN = dtOriginal.Rows[i]["SS #"].ToString().Trim();
                                        if (String.IsNullOrEmpty(strSSN))
                                        {
                                            strSSN = "         ";
                                        }
                                        else
                                        {
                                            bSSN = true;
                                        }

                                        String strDayTotal = dtOriginal.Rows[i]["day total"].ToString().Trim();
                                        if (String.IsNullOrEmpty(strDayTotal))
                                        {
                                            strDayTotal = "         ";
                                        }
                                        else
                                        {
                                            bDayTotal = true;
                                        }

                                        if ((bEmployee) && (bSSN) && !(bTier) && !(bDayTotal))
                                        {
                                            nRowId = 1; // employee id#
                                        }
                                        else if ((bEmployee) && !(bSSN) && !(bTier) && !(bDayTotal))
                                        {
                                            strOccCode = dtOriginal.Rows[i]["Employee"].ToString().Trim();
                                            nRowId = 2; // occupation code
                                        }
                                        else if ((bEmployee) && !(bSSN) && (bTier) && !(bDayTotal))
                                        {
                                            nRowId = 3; // Tier
                                        }
                                        else if ((bEmployee) && !(bSSN) && !(bTier) && (bDayTotal))
                                        {
                                            nRowId = 4; // Work Detail
                                        }
                                        else
                                        {
                                            nRowId = 0;
                                        }

                                        dtOriginal.Rows[i]["flag"] = Convert.ToString(nRowId);
                                        switch (nRowId)
                                        {
                                            case 2:
                                            case 3:
                                            case 4: 
                                                dtOriginal.Rows[i]["occ_code_in"] = strOccCode;
                                                break;
                                        }
                                        switch(strTierStub)
                                        {
                                            case "TIER":
                                                string filterExp = "tier = '" + strTier.Trim() +  "'";
                                                DataRow[] drResults;
                                                drResults = dtFialkContracts.Select(filterExp);
                                                if (drResults.Length > 0)
                                                {
                                                    idContract = "0" + drResults[0]["idContract"].ToString().Trim();
                                                }
                                                dtOriginal.Rows[i]["idContract"] = Convert.ToInt32(idContract);
                                                break;
                                            default:
                                                dtOriginal.Rows[i]["idContract"] = Convert.ToInt32(idContract);
                                                break; 
                                        }
                                        
                                    }
                                    dtOriginal.AcceptChanges();
                                    dgvOriginal.DataSource = dtOriginal;



                                    // /////////////////////////////////////////////////
                                    // 2013-11-13
                                    // Barry Fialk distinct code codes from import file
                                    // /////////////////////////////////////////////////
                                    // DataTable dtCostCodes = dtOriginal.DefaultView.ToTable("costcodes", true, "employee");
                                    //DataTable dtCostCodes = new DataTable();
                                    DataTable dtCostCodes = dtOriginal.Clone();
                                    //dtCostCodes.Columns.Add("cost_code", Type.GetType("System.String"));
                                    
                                    string filterCostCodes = "flag = '4'";
                                    String strWorkStartDate = String.Empty;
                                    DataRow[] drCostCodeResults;
                                    drCostCodeResults = dtOriginal.Select(filterCostCodes, "Employee");
                                    if (drCostCodeResults.Length > 0)
                                    {
                                        for (int i=0; i < drCostCodeResults.Length; i++)
                                        {
                                            //dtCostCodes.ImportRow(drCostCodeResults[i]);
                                            DataRow dr = drCostCodeResults[i];
                                            //dtCostCodes.Rows.Add(drCostCodeResults[i]);
                                            dtCostCodes.ImportRow(dr);
                                        }
                                        // var query = drCostCodeResults.Select(x => x.Field<int>("Value")).Distinct();

                                        // foreach (var value in query)
                                        // {
                                        //    Console.WriteLine(value);
                                        // }
                                    }
                                    for (int i = dtCostCodes.Columns.Count - 1; i > 0; i--)
                                    {
                                        dtCostCodes.Columns.RemoveAt(i);
                                    }
                                    dtCostCodes.Columns[0].ColumnName = "Excel Cost Code";
                                    dtCostCodes.Columns.Add("CapsPay_Cost_Code", Type.GetType("System.String"));
                                    dtCostCodes.Columns.Add("Work Date", Type.GetType("System.String"));
                                    dtCostCodes.Columns.Add("Tier", Type.GetType("System.String"));
                                    dtCostCodes.Columns.Add("Project Zip", Type.GetType("System.String"));
                                    dtCostCodes.Columns.Add("Project State", Type.GetType("System.String"));
                                    dtCostCodes.Columns.Add("Project City", Type.GetType("System.String"));
                                    dtCostCodes.Columns.Add("Project Local Code", Type.GetType("System.String"));
                                    for (int i = 0; i < dtCostCodes.Rows.Count; i++)
                                    {
                                        dtCostCodes.Rows[i]["CapsPay_Cost_Code"] = dtCostCodes.Rows[i]["Excel Cost Code"];
                                        strWorkStartDate = dtCostCodes.Rows[i]["CapsPay_Cost_Code"].ToString().Trim();
                                        if (strWorkStartDate.Length < 6)
                                        {
                                            strWorkStartDate = dtWorkStart.ToString();
                                        }
                                        else
                                        {
                                            strWorkStartDate = "20" + strWorkStartDate.Substring(4, 2) + "-" + strWorkStartDate.Substring(0, 2) + "-" + strWorkStartDate.Substring(2, 2); 
                                        }
                                        dtCostCodes.Rows[i]["Work Date"] = strWorkStartDate;
                                        dtCostCodes.Rows[i]["Project City"] = strLocationCity;
                                        dtCostCodes.Rows[i]["Project State"] = strLocationState;
                                        dtCostCodes.Rows[i]["Project Zip"] = strLocationZip;

                                    }

                                    dtCostCodes.AcceptChanges();
                                    System.Console.WriteLine("all cost codes rows={0}", dtCostCodes.Rows.Count);
                                    DataTable distinctTable = dtCostCodes.DefaultView.ToTable(true);
                                    dgvCostCodes.DataSource = distinctTable;
                                    // dgvCostCodes.DataSource = dtCostCodes;
                                    System.Console.WriteLine("distinct cost codes rows={0}", distinctTable.Rows.Count);


                                    BarryFialkCostcode bfcc = new BarryFialkCostcode();
                                    bfcc.CostCodeInputTable = distinctTable;
                                    bfcc.TheParentForm = this;
                                    bfcc.ProjectLocationsInputTable = (DataTable) dgvProjectLocations.DataSource;
                                    bfcc.Show();
                                    return 0;
                                }
                            }

        private void button2_Click(object sender, EventArgs e)
        {

//            cvi.IsAlpha(this.tbxExcelSpreadsheetToImport.Text);
            cvi.BatchId = this.cbxBatchNumber.Text.ToString();

            //CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            //cvi.CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLProduction;
            //cvi.SchemaFormat = "Column_Name_Id";
           cvi.CapsPayInvokeImporter();
            
            
        }





    }
}






















