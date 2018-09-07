#define NO_INSERT
// #define USING_WORKEND_DATE

using System;
using System.Collections.Generic;
//using System.Linq;
using System.Text;
using System.Data;
using System.Threading;


using System.ComponentModel;
using System.Drawing;
// using System.Linq;
using System.Windows.Forms;


using System.IO;
//using LumenWorks.Framework.IO.Csv;
//using Excel;



namespace CAPSCSVInterface
{

    public class CVenueInterface
    {
        public enum SearchOptions { EQUALS, BEGINS_WITH, ENDS_WITH, CONTAINS };
        public enum ColumnType { EMPLOYEE, COST_CODE, OCCUPATION_CODE};


        public Form ParentForm;

        private DataTable m_InputTable;
        private DataTable m_EmployeeList;
        private DataTable m_ContractList;
        private DataTable m_ProjectList;
        private DataTable m_TimeCards;
        private DataTable m_ClientProductionJobNumbers;
        private DataTable m_MissingClientProductionJobNumbers;
        private DataTable m_Errors;
        private DataTable m_DefaultInterfaceFormatSettings;
        private DataTable m_DefaultCostGroupSettings;
        private DataTable m_SSNList;

        

        private string m_CustomerNumber;
        private string m_ClientId;
        private string m_ClientName;
        private string m_ProjectId;
        private string m_ProjectName;
        private string m_ProjectLocation;
        private string m_JobNumber;
        private string m_TransactionNumber;
        private string m_BatchId;
        private string m_BatchNumber;
        private string m_FileName;
        private string m_Description;
        private string m_ContractId;
        private string m_ContractName;
        private string m_InputFormat;



        private string m_WorkStreet;
        private string m_WorkCity;
        private string m_WorkState;
        private string m_WorkZip;
        private string m_WorkCountry;

        private string m_PayPeriod;

        private string m_SchemaFormat;

        private string m_WriteServer;
        private string m_WriteDatabase;
        private string m_WriteUserId;
        private string m_WritePassword;
        private string m_WriteConnectionString;

        private string m_ReadServer;
        private string m_ReadDatabase;
        private string m_ReadUserId;
        private string m_ReadPassword;
        private string m_ReadConnectionString;

        private string m_SourceServer;
        private string m_SourceDatabase;
        private string m_SourceUserId;
        private string m_SourcePassword;
        private string m_SourceConnectionString;

        private string m_TimecardImportFileName;
        private string m_EmployeeImportFileName;

        private Boolean m_TimecardImport;
        private Boolean m_EmployeeImport;

        private Boolean m_UseWeekStartDate = false;
        private Boolean m_UseWorkEndDate = false;
        private String m_StartOfWorkWeek = String.Empty;


        private string m_CapsPayImportInvokeURL;
        private System.Windows.Forms.DateTimePicker dtWorkStart;

        private string m_Status;
        private int m_idEor;


        private DataTable m_BatchImportLevelErrors;
        private DataTable m_TimecardImportLevelErrors;
        List<string> m_InvalidEmployeeList = new List<string>();


        private System.Windows.Forms.ToolStripLabel m_ParentStatusLabel;


        public String[] InvalidEmployeeList
        {
            get
            {
                return m_InvalidEmployeeList.ToArray();
            }
        }




        public Boolean IsAlpha(String strInput)
        {
            Boolean hasAlpha = false;
            foreach (char c in strInput)
            {
                hasAlpha = char.IsLetter(c);
                if (hasAlpha.Equals(true))
                    break;
            }
            return hasAlpha;
        }


        public Boolean IsNumber(String s)
        {
            Boolean value = true;
            foreach (Char c in s.ToCharArray())
            {
                value = value && (Char.IsDigit(c) || c.Equals('.'));
            }

            return value;
        }



        public Boolean ValidateSSN(ref String ssn)
        {
            Boolean valid = false;
            ssn = ssn.Replace("-", "").Replace(" ", "").Replace(".", "");
            if (IsAlpha(ssn).Equals(true))
            {
                valid = false;
            }
            else
            {
                if (ssn.Length == 7) ssn = "00" + ssn;
                else if (ssn.Length == 8) ssn = "0" + ssn;
                if (ssn.Length == 9)
                {
                    if (ssn.Substring(0, 3).Equals("000") || ssn.Substring(0, 3).Equals("666") || ssn.Substring(3, 2).Equals("00") || ssn.Substring(5, 4).Equals("0000"))
                    {
                        valid = false;
                    }
                    else if (ssn.Equals("078051120")) valid = false;
                    else if (ssn.Equals("111111111")) valid = false;
                    else if (ssn.Equals("123456789")) valid = false;
                    else if (ssn.Equals("219099999")) valid = false;
                    else if (ssn.Equals("999999999")) valid = false;
                    else if (ssn.Equals("987654320")) valid = false;
                    else if (ssn.Equals("987654321")) valid = false;
                    else if (ssn.Equals("987654322")) valid = false;
                    else if (ssn.Equals("987654323")) valid = false;
                    else if (ssn.Equals("987654324")) valid = false;
                    else if (ssn.Equals("987654325")) valid = false;
                    else if (ssn.Equals("987654326")) valid = false;
                    else if (ssn.Equals("987654327")) valid = false;
                    else if (ssn.Equals("987654328")) valid = false;
                    else if (ssn.Equals("987654329")) valid = false;
                    else valid = true;
                }
                else valid = false;
            }
            return (valid);
        }





        public System.Windows.Forms.ToolStripLabel ParentStatusLabel
        {
            set
            {
                m_ParentStatusLabel = value;
            }
        }

        private Queue<string> q_BatchesProcessed = new Queue<string>();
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
                }
        */
        public Queue<string> BatchesProcessed
        {
            get
            {
                return q_BatchesProcessed;
            }
        }


        public static Boolean DateVariantToDateTime(String strIncomingDateValue, out DateTime dtOutput, out String strDateValueOutput)
        {
            Boolean bValidDate = false;
            Double nExcelDateTime = 0;

            strDateValueOutput = strIncomingDateValue;

            bValidDate = DateTime.TryParse(strIncomingDateValue, out dtOutput);
            if ((!bValidDate) && (strIncomingDateValue.Trim().Length > 0))
            {
                try
                {
                    nExcelDateTime = Convert.ToDouble(strIncomingDateValue);
                    strDateValueOutput = DateTime.FromOADate(nExcelDateTime).ToString();
                    bValidDate = DateTime.TryParse(strDateValueOutput, out dtOutput);
                }
                catch (Exception exInner)
                {
                    bValidDate = false;
                    System.Console.WriteLine(exInner.Message);
                    System.Console.WriteLine(exInner.StackTrace);
                }
            }
            return (bValidDate);
        }


        public DataTable BatchImportLevelErrors
        {
            get
            {
                return m_BatchImportLevelErrors;
            }
            set
            {
                m_BatchImportLevelErrors = value;
            }
        }



        public DataTable DefaultCostGroupSettings
        {
            get
            {
                return m_DefaultCostGroupSettings;
            }
            set
            {
                m_DefaultCostGroupSettings = value;
            }
        }

        public DataTable DefaultInterfaceFormatSettings
        {
            get
            {
                return m_DefaultInterfaceFormatSettings;
            }
            set
            {
                m_DefaultInterfaceFormatSettings = value;
            }
        }

        public DataTable EmployeeList
        {
            get
            {
                return m_EmployeeList;
            }
            set
            {
                m_EmployeeList = value;
            }
        }

        public DataTable ErrorLog
        {
            get
            {
                return m_Errors;
            }
            set
            {
                m_Errors = value;
            }
        }



        public int idEor
        {
            get
            {
                return m_idEor;
            }
            set
            {
                m_idEor = value;
            }
        }

        public DataTable SSNList
        {
            get
            {
                return m_SSNList;
            }
            set
            {
                m_SSNList = value;
            }
        }


        public DataTable TimeCards
        {
            get
            {
                return m_TimeCards;
            }
            set
            {
                m_TimeCards = value;
            }
        }



        public DataTable ClientProductionJobNumbers
        {
            get
            {
                return m_ClientProductionJobNumbers;
            }
            set
            {
                m_ClientProductionJobNumbers = value;
            }
        }


        public DataTable MissingClientProductionJobNumbers
        {
            get
            {
                return m_MissingClientProductionJobNumbers;
            }
            set
            {
                m_MissingClientProductionJobNumbers = value;
            }
        }

        public DataTable ContractList
        {
            get
            {
                return m_ContractList;
            }
            set
            {
                m_ContractList = value;
                m_ContractList.TableName = "ContractList";
            }
        }

        public DataTable ProjectList
        {
            get
            {
                return m_ProjectList;
            }
            set
            {
                m_ProjectList = value;
            }
        }

        public DataTable TimecardImportLevelErrors
        {
            get
            {
                return m_TimecardImportLevelErrors;
            }
            set
            {
                m_TimecardImportLevelErrors = value;
            }
        }


        public string BatchId
        {
            get
            {
                return m_BatchId;
            }
            set
            {
                m_BatchId = value;
            }
        }



        public string ContractId
        {
            get
            {
                return m_ContractId;
            }
            set
            {
                m_ContractId = value;
            }
        }


        public string ContractName
        {
            get
            {
                return m_ContractName;
            }
            set
            {
                m_ContractName = value;
            }
        }

        public Boolean UseWeekStartDate
        {
            get
            {
                return m_UseWeekStartDate;
            }
            set
            {
                m_UseWeekStartDate = value;
            }
        }

        public Boolean UseWorkEndDate
        {
            get
            {
                return m_UseWorkEndDate;
            }
            set
            {
                m_UseWorkEndDate = value;
            }
        }


        public string ClientId
        {
            get
            {
                return m_ClientId;
            }
            set
            {
                m_ClientId = value;
            }
        }


        public string ClientName
        {
            get
            {
                return m_ClientName;
            }
            set
            {
                m_ClientName = value;
            }
        }

        public string Description
        {
            get
            {
                return m_Description;
            }
            set
            {
                m_Description = value;
            }
        }


        public string FileName
        {
            get
            {
                return m_FileName;
            }
            set
            {
                m_FileName = value;
            }
        }

        public string InputFormat
        {
            get
            {
                return m_InputFormat.Trim();
            }
            set
            {
                m_InputFormat = value.Trim();
                m_DefaultInterfaceFormatSettings = GetIncomingInterfaceColumnMapping(m_InputFormat);
            }
        }

        public string ProjectId
        {
            get
            {
                return m_ProjectId;
            }
            set
            {
                m_ProjectId = value;
            }
        }


        public string ProjectName
        {
            get
            {
                return m_ProjectName;
            }
            set
            {
                m_ProjectName = value;
            }
        }


        public string ProjectLocation
        {
            get
            {
                return m_ProjectLocation;
            }
            set
            {
                m_ProjectLocation = value;
            }
        }

        public string StartOfWorkWeek
        {
            get
            {
                return m_StartOfWorkWeek;
            }
            set
            {
                m_StartOfWorkWeek = value;
            }
        }



        public string Status
        {
            get
            {
                return m_Status;
            }
            set
            {
                m_Status = value;
            }
        }


        public string WorkStreet
        {
            get
            {
                return m_WorkStreet;
            }
            set
            {
                m_WorkStreet = value;
            }
        }

        public string WorkCity
        {
            get
            {
                return m_WorkCity;
            }
            set
            {
                m_WorkCity = value;
            }
        }

        public System.Windows.Forms.DateTimePicker WorkStartDate
        {
            get
            {
                return dtWorkStart;
            }
            set
            {
                dtWorkStart = value;
            }
        }

        public string WorkState
        {
            get
            {
                return m_WorkState;
            }
            set
            {
                m_WorkState = value;
            }
        }

        public string WorkZip
        {
            get
            {
                return m_WorkZip;
            }
            set
            {
                m_WorkZip = value;
            }
        }

        public string WorkCountry
        {
            get
            {
                return m_WorkCountry;
            }
            set
            {
                m_WorkCountry = value;
            }
        }


        public string PayPeriod
        {
            get
            {
                return m_PayPeriod;
            }
            set
            {
                m_PayPeriod = value;
            }
        }

        public bool ColumnExists(DataTable reader, string columnName)
        {

            for (int i = 0; i < reader.Columns.Count; i++)
            {
                if (reader.Columns[i].ColumnName.Equals(columnName, StringComparison.InvariantCultureIgnoreCase))
                {
                    return true;
                }
            }
            return false;
        }

        
        
        
        public Boolean IsEmployeeImport
        {
            get
            {
                return m_EmployeeImport;
            }
            set
            {
                m_EmployeeImport = value;
                m_TimecardImport = !value;
            }
        }

        public Boolean IsTimecardImport
        {
            get
            {
                return m_TimecardImport;
            }
            set
            {
                m_EmployeeImport = !value;
                m_TimecardImport = value;
            }
        }


        public string EmployeeImportFileName
        {
            get
            {
                return m_EmployeeImportFileName;
            }
            set
            {
                m_EmployeeImportFileName = value;
            }
        }

        public string TimecardImportFileName
        {
            get
            {
                return m_TimecardImportFileName;
            }
            set
            {
                m_TimecardImportFileName = value;
            }
        }


        public DataTable InputTable
        {
            get
            {
                return m_InputTable;
            }
            set
            {
                m_InputTable = value;
            }
        }

        public string CustomerNumber
        {
            get
            {
                return m_CustomerNumber;
            }
            set
            {
                m_CustomerNumber = value;
            }
        }

        public string JobNumber
        {
            get
            {
                return m_JobNumber;
            }
            set
            {
                m_JobNumber = value;
            }
        }


        public string SchemaFormat
        {
            get
            {
                return m_SchemaFormat;
            }
            set
            {
                m_SchemaFormat = value;
            }
        }


        public string TransactionNumber
        {
            get
            {
                return m_TransactionNumber;
            }
            set
            {
                m_TransactionNumber = value;
            }
        }



        public string WriteConnectionString
        {
            get
            {
                return m_WriteConnectionString;
            }
            set
            {
                m_WriteConnectionString = value;
            }
        }

        public string WriteServer
        {
            get
            {
                return m_WriteServer;
            }
            set
            {
                m_WriteServer = value;

            }
        }

        public string WriteDatabase
        {
            get
            {
                return m_WriteDatabase;
            }
            set
            {
                m_WriteDatabase = value;
            }
        }

        public string WriteUserId
        {
            get
            {
                return m_WriteUserId;
            }
            set
            {
                m_WriteUserId = value;
            }
        }

        public string WritePassword
        {
            get
            {
                return m_WritePassword;
            }
            set
            {
                m_WritePassword = value;
            }
        }



        public string ReadConnectionString
        {
            get
            {
                return m_ReadConnectionString;
            }
            set
            {
                m_ReadConnectionString = value;
            }
        }

        public string ReadServer
        {
            get
            {
                return m_ReadServer;
            }
            set
            {
                m_ReadServer = value;

            }
        }

        public string ReadDatabase
        {
            get
            {
                return m_ReadDatabase;
            }
            set
            {
                m_ReadDatabase = value;
            }
        }

        public string ReadUserId
        {
            get
            {
                return m_ReadUserId;
            }
            set
            {
                m_ReadUserId = value;
            }
        }

        public string ReadPassword
        {
            get
            {
                return m_ReadPassword;
            }
            set
            {
                m_ReadPassword = value;
            }
        }


        public string SourceConnectionString
        {
            get
            {
                return m_SourceConnectionString;
            }
            set
            {
                m_SourceConnectionString = value;
            }
        }

        
        public string SourceServer
        {
            get
            {
                return m_SourceServer;
            }
            set
            {
                m_SourceServer = value;
            }
        }

        public string SourceDatabase
        {
            get
            {
                return m_SourceDatabase;
            }
            set
            {
                m_SourceDatabase = value;
            }
        }

        public string SourceUserId
        {
            get
            {
                return m_SourceUserId;
            }
            set
            {
                m_SourceUserId = value;
            }
        }

        public string SourcePassword
        {
            get
            {
                return m_SourcePassword;
            }
            set
            {
                m_SourcePassword = value;
            }
        }



        public string CapsPayImportInvokeURL
        {
            get
            {
                return m_CapsPayImportInvokeURL;
            }
            set
            {
                m_CapsPayImportInvokeURL = value;
            }
        }


        public CVenueInterface()
        {
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            CustomerNumber = "";
            ClientId = "";
            ClientName = "";
            ProjectId = "";
            ProjectName = "";
            JobNumber = "";
            BatchId = "";
            WorkZip = "";

            WriteServer = "";
            WriteDatabase = "";
            WriteUserId = "";
            WritePassword = "";
            WriteConnectionString = "";

            ReadServer = "";
            ReadDatabase = "";
            ReadUserId = "";
            ReadPassword = "";
            ReadConnectionString = "";


            SourceServer = "";
            SourceDatabase = "";
            SourceUserId = "";
            SourcePassword = "";
            SourceConnectionString = "";
            if (this.WriteServer.ToLower().Contains("prod"))
            {
                CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLProduction;
            }
            else
            {
                if ((this.WriteServer.ToLower().Contains("test")) || (this.WriteServer.ToLower().Contains("tst")))
                {
                    CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLTest;
                }
                else
                {
                    if ((this.WriteServer.ToLower().Contains("stage")) || (this.WriteServer.ToLower().Contains("stg")))
                        CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLStage;
                    else 
                        CapsPayImportInvokeURL = appSettings.CapsPayImportInvokeURLDev;
                }
            }
            m_PayPeriod = "WK";

            DataTable dtErrorLog = new DataTable();
            dtErrorLog.Columns.Add("nbatchid", Type.GetType("System.Int32"));
            dtErrorLog.Columns.Add("creference", Type.GetType("System.String"));
            dtErrorLog.Columns.Add("cdescript", Type.GetType("System.String"));
            dtErrorLog.Columns.Add("dadded_on", Type.GetType("System.DateTime"));
            dtErrorLog.Columns.Add("id", Type.GetType("System.Int32"));
            dtErrorLog.Columns.Add("ctablename", Type.GetType("System.String"));
            dtErrorLog.Columns.Add("csortorder", Type.GetType("System.String"));
            if (this.ErrorLog == null)
            {
                this.ErrorLog = dtErrorLog.Copy();
            }
        }

        public DataRow AddBlankTimecardRow(ref DataTable dtInput)
        {
            DataRow drNew = dtInput.NewRow();
            dtInput.ImportRow(drNew);
            return (drNew);
        }



        public int AddClientProductionJobNumber(DataRow drIn)
        {
            String strProdJobNumber = String.Empty;
            int nProdJobNumber = 0, nRowsAdded = 0;
            String strQueryMaxClientProductionId = "SELECT MAX(prod_job_num) prod_job_num FROM cl_client_prod_job_num WHERE idClient = " + ClientId.ToString() + " ";
            String strInsertRow = "INSERT INTO cl_client_prod_job_num (idClient, prod_job_num, description, update_count, create_datetime, update_datetime, update_user) VALUES (@idClient, @prod_job_num, @description, @update_count, @create_datetime, @update_datetime, @update_user) ";

            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strQueryMaxClientProductionId = "SELECT MAX(prod_job_num) prod_job_num FROM capspay.cl_client_prod_job_num WHERE Client_Id = " + ClientId.ToString() + " ";
                strInsertRow = "INSERT INTO capspay.cl_client_prod_job_num (Client_Id, prod_job_num, description, update_count, created_on, updated_on, updated_by) VALUES (@idClient, @prod_job_num, @description, @update_count, @create_datetime, @update_datetime, @update_user) ";
            }

            DataTable dtCPJ = new DataTable();
            String strProjectGLColumn = String.Empty;
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            
            
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if (ReadServer.Trim().Length == 0)
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId).Replace("{pwd}", this.ReadPassword);
            }
            ReadConnection.Open();
            if (ReadConnection.State == ConnectionState.Open)
            {
                System.Data.SqlClient.SqlCommand cmdReader = new System.Data.SqlClient.SqlCommand();
                cmdReader.CommandText = strQueryMaxClientProductionId;
                cmdReader.Connection = ReadConnection;
                cmdReader.Prepare();
                System.Data.SqlClient.SqlDataReader reader = cmdReader.ExecuteReader();
                if (reader.HasRows)
                {
                    while (reader.Read())
                    {
                        strProdJobNumber = reader["prod_job_num"].ToString();
                    }
                }
                try
                {
                    nProdJobNumber = Convert.ToInt32(strProdJobNumber);
                    nProdJobNumber++;
                }
                catch (Exception ex)
                {
                    nProdJobNumber = 1;
                }

                System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
                if (WriteServer.Trim().Length == 0)
                {
                    WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
                }
                else
                {
                    WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId).Replace("{pwd}", this.WritePassword);
                }
                WriteConnection.Open();
                if (WriteConnection.State == ConnectionState.Open)
                {
                    System.Data.SqlClient.SqlCommand cmdWrite = new System.Data.SqlClient.SqlCommand();
                    cmdWrite.CommandText = strInsertRow;
                    cmdWrite.Connection = WriteConnection;
                    cmdWrite.Parameters.Add("@idClient", System.Data.SqlDbType.Int).Value = drIn["idClient"];
                    cmdWrite.Parameters.Add("@prod_job_num", System.Data.SqlDbType.VarChar).Value = strProdJobNumber;
                    cmdWrite.Parameters.Add("@description", System.Data.SqlDbType.VarChar).Value = drIn["description"];
                    cmdWrite.Parameters.Add("@Deleted", System.Data.SqlDbType.Int).Value = drIn["Deleted"];
                    cmdWrite.Parameters.Add("@update_count", System.Data.SqlDbType.Int).Value = drIn["update_count"];
                    cmdWrite.Parameters.Add("@create_datetime", System.Data.SqlDbType.VarChar).Value = drIn["create_datetime"];
                    cmdWrite.Parameters.Add("@update_datetime", System.Data.SqlDbType.VarChar).Value = drIn["update_datetime"];
                    cmdWrite.Parameters.Add("@update_user", System.Data.SqlDbType.Int).Value = drIn["update_user"];
                    cmdWrite.Prepare();
                    nRowsAdded = cmdWrite.ExecuteNonQuery();
                    WriteConnection.Close();
                }
                ReadConnection.Close();
            }
            return (nRowsAdded);
        }

        public void AddCostCodesToCapsPay(DataTable dtInput)
        {
            /*
            1.)  assign a default value of '1' for cpj
            2.)  create cost code if one does not already exist in cc_cost_code
            3.)  create cost code if one does not already exist in cc_cost_group_detail (reverse look-up to match on column E)
             */
            if (dtInput.Columns.Contains("cost_code") && dtInput.Columns.Contains("job_gl"))
            {
                DataTable dtCostGroup = new DataTable();
                int idProject = 0, idProjectOld = 0;
                for (int i = 0; i < dtInput.Rows.Count; i++)
                {
                    idProject = Convert.ToInt32(dtInput.Rows[i]["idProject"]);
                    if (idProject != idProjectOld)
                    {
                        dtCostGroup = GetCostGroupSettings(idProject);
                        idProjectOld = idProject;
                    }
                    int nID = AddCostCodeToCostCodeTable(dtCostGroup, dtInput.Rows[i]["cost_code"].ToString(), dtInput.Rows[i]["job_gl"].ToString());
                    dtInput.Rows[i]["idcost_code"] = nID;
                    AddCostCodeToCostGroupTable(dtCostGroup, nID, dtInput.Rows[i]["job_gl"].ToString());
                }
                dtInput.AcceptChanges();
            }
        }


        public Int32 AddCostCodeToCostCodeTable(DataTable dtCostGroupSettings, String strCostCode, String strDescription)
        {
            Int32 nID = 0;
            DataTable dtCostCode = new DataTable();
            /*
             * 1. insert row in cc_cost_code
             * 2. get id() of new row from cc_cost_code
             * 3. get cl_client.idcost_group
             * 3. insert row in cc_cost_group_detail (foreign keys: cc_cat_type.cat_type, cc_overhead_type.overhead_type)
             */

            String strSelect = " SELECT * FROM cc_cost_code " +
                                " WHERE Deleted = 0  " +
                                " AND tk1_val = '@cost_code' ";


            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strSelect = " SELECT * FROM capspay.cc_cost_code " +
                                    " WHERE Is_Deleted = 0  " +
                                    " AND tk1_val = '@cost_code' ";
            }

            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if (this.ReadServer.Trim().Length == 0)
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            // System.Console.ReadLine("connection open\n");
           System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
            cmd.Connection = ReadConnection;

            ReadConnection.Open();
            if (ReadConnection.State == ConnectionState.Open)
            {
                String strQuery = strSelect.Replace("@cost_code", strCostCode);
                cmd.CommandText = strQuery;
                cmd.CommandType = CommandType.Text;
                cmd.CommandTimeout = 900;
                // cmd.CommandType = CommandType.StoredProcedure;
                cmd.Prepare();
                System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                if (reader.HasRows)
                {
                    dtCostCode.Load(reader);
                    if (this.SchemaFormat.Equals("Column_Name_Id"))
                    {
                        nID = Convert.ToInt32(dtCostCode.Rows[0]["Cost_code_Id"].ToString());
                    }
                    else
                    {
                        nID = Convert.ToInt32(dtCostCode.Rows[0]["idCost_code"].ToString());
                    }
                }
                reader.Close();
            }
            ReadConnection.Close();

            if (dtCostCode.Rows.Count <= 0)
            {
                int nCapsPayUserId = GetCapsPayUserId();

                System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
                if (WriteServer.Trim().Length == 0)
                {
                    WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
                }
                else
                {
                    WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId).Replace("{pwd}", this.WritePassword);
                }

                WriteConnection.Open();

                //            System.Console.WriteLine("Employee CPFormat row count={0}\n", dtInput.Rows.Count);

                if (WriteConnection.State == ConnectionState.Open)
                {
                    System.Data.SqlClient.SqlCommand cmdWrite = new System.Data.SqlClient.SqlCommand();
                    cmdWrite.Connection = WriteConnection;
                    cmdWrite.CommandType = CommandType.Text;
                    //cmdWrite.CommandText = "INSERT INTO vi_CAPSCSVInterface_batch (file_name, description, Client_Name, Proj_Name, create_datetime) VALUES (@file_name, @description, @Client_Name, @Proj_Name, @create_datetime)";

                    cmdWrite.CommandText = "INSERT INTO cc_cost_code ( " +
                        " idEor, tk1_val, description, acct_type, Deleted, update_count, update_datetime, update_user " +
                        " ) VALUES ( " +
                        " @idEor, @tk1_val, @description, @acct_type, @Deleted, @update_count, @update_datetime, @update_user ) ";

                    if (this.SchemaFormat.Equals("Column_Name_Id"))
                    {
                    cmdWrite.CommandText = "INSERT INTO capspay.cc_cost_code ( " +
                        " Eor_Id, tk1_val, description, acct_type, Is_Deleted, update_count, updated_on, updated_by " +
                        " ) VALUES ( " +
                        " @idEor, @tk1_val, @description, @acct_type, @Deleted, @update_count, @update_datetime, @update_user ) " ;
                    }
                        
                    cmdWrite.Parameters.Add("@idEor", System.Data.SqlDbType.BigInt);
                    cmdWrite.Parameters.Add("@tk1_val", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@description", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@acct_type", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@Deleted", System.Data.SqlDbType.Bit);
                    cmdWrite.Parameters.Add("@update_count", System.Data.SqlDbType.Int);
                    cmdWrite.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime);
                    cmdWrite.Parameters.Add("@update_user", System.Data.SqlDbType.Int);

                    cmdWrite.Prepare();
                    for (int i = 0; i < dtCostGroupSettings.Rows.Count; i++)
                    {
                        // "SSN","First Name","Last Name","Middle Initial","Address 1","Address 2","City","State","Zip Code","Telephone 1","Gender","Race / Ethnicity","EEO-1 Category","Birthdate","Hire Date","Re-Hire Date","Service Date","Date Terminated","Misc 4 Info","Misc 1 Info","Misc 2 Info","Misc 3 Info","Union Code","State","State","Eligible for Rehire","I9 Exp Date","Term Reason Code","Status","Pay Rate","Workers Comp Code","Department","Team / Area","Work Type"
                        cmdWrite.Parameters["@idEor"].Value = dtCostGroupSettings.Rows[i]["idEOR"];
                        cmdWrite.Parameters["@tk1_val"].Value = strCostCode;
                        cmdWrite.Parameters["@description"].Value = strDescription;
                        cmdWrite.Parameters["@acct_type"].Value = dtCostGroupSettings.Rows[i]["acct_type"];
                        cmdWrite.Parameters["@Deleted"].Value = 0;
                        cmdWrite.Parameters["@update_count"].Value = 0;
                        cmdWrite.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                        cmdWrite.Parameters["@update_user"].Value = nCapsPayUserId;
                        cmdWrite.Prepare();
                        cmdWrite.ExecuteNonQuery();
                        String strLastID = " SELECT LAST_INSERT_ID(); ";
                        cmdWrite.CommandText = strLastID;
                        nID = (Int32) cmdWrite.ExecuteScalar();
                    }
                    cmdWrite.Connection.Close();
                    WriteConnection.Close();
                }
            }
            return (nID);
        }

        public void AddCostCodeToCostGroupTable(DataTable dtCostGroupSettings, Int32 idCost_code, String strDescription)
        {
            if (idCost_code > 0)
            {
                DataTable dtCostCode = new DataTable();

                /*
                 * 1. insert row in cc_cost_code
                 * 2. get id() of new row from cc_cost_code
                 * 3. get cl_client.idcost_group
                 * 3. insert row in cc_cost_group_detail (foreign keys: cc_cat_type.cat_type, cc_overhead_type.overhead_type)
                 */


                String strSelect = " SELECT * FROM cc_cost_group_detail " +
                                    " WHERE Deleted = 0  " +
                                    " AND idCost_group = '@idCost_group' " +
                                    " AND idCost_code = '@idCost_code' ";
                if (this.SchemaFormat.Equals("Column_Name_Id"))
                {
                    strSelect = " SELECT * FROM capspay.cc_cost_group_detail " +
                                                        " WHERE Is_Deleted = 0  " +
                                                        " AND Cost_Group_Id = '@idCost_group' " +
                                                        " AND Cost_Code_Id = '@idCost_code' ";
                }

                CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
                System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
                if (this.ReadServer.Trim().Length == 0)
                {
                    ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
                }
                else
                {
                    ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
                }

                // System.Console.ReadLine("connection open\n");
               System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = ReadConnection;

                ReadConnection.Open();
                if (ReadConnection.State == ConnectionState.Open)
                {
                    Int32 idCost_group = Convert.ToInt32(dtCostGroupSettings.Rows[0]["idCost_group"].ToString());
                    String strQuery = strSelect.Replace("@idCost_code", idCost_code.ToString()).Replace("@idCost_group", idCost_group.ToString());
                    cmd.CommandText = strQuery;
                    cmd.CommandType = CommandType.Text;
                    cmd.CommandTimeout = 900;
                    // cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Prepare();
                    System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                    if (reader.HasRows)
                    {
                        dtCostCode.Load(reader);
                    }
                    reader.Close();
                }
                ReadConnection.Close();

                if (dtCostCode == null)
                {
                    cmd = new System.Data.SqlClient.SqlCommand();

                    int nCapsPayUserId = GetCapsPayUserId();

                    System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
                    if (WriteServer.Trim().Length == 0)
                    {
                        WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
                    }
                    else
                    {
                        WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId).Replace("{pwd}", this.WritePassword);
                    }

                    WriteConnection.Open();

                    //            System.Console.WriteLine("Employee CPFormat row count={0}\n", dtInput.Rows.Count);

                    if (WriteConnection.State == ConnectionState.Open)
                    {
                       System.Data.SqlClient.SqlCommand cmdWrite = new System.Data.SqlClient.SqlCommand();
                        cmdWrite.Connection = WriteConnection;
                        cmdWrite.CommandType = CommandType.Text;
                        cmdWrite.CommandTimeout = 900;
                        //cmdWrite.CommandText = "INSERT INTO vi_CAPSCSVInterface_batch (file_name, description, Client_Name, Proj_Name, create_datetime) VALUES (@file_name, @description, @Client_Name, @Proj_Name, @create_datetime)";

                        cmdWrite.CommandText = "INSERT INTO cc_cost_group_detail ( " +
                            " idcost_group, idcost_code, description, idCat_type, Deleted, update_count, update_datetime, update_user " +
                            " ) VALUES ( " +
                            " @idcost_group, @idcost_code, @description, @idCat_type, @Deleted, @update_count, @update_datetime, @update_user) ";

                        if (this.SchemaFormat.Equals("Column_Name_Id"))
                        {
                            cmdWrite.CommandText = "INSERT INTO CapsPay.cc_cost_group_detail ( " +
                                " cost_group_id, cost_code_id, description, Cat_type_Id, Is_Deleted, update_count, updated_on, updated_by " +
                                " ) VALUES ( " +
                                " @idcost_group, @idcost_code, @description, @idCat_type, @Deleted, @update_count, @update_datetime, @update_user) ";

                        }

                        cmdWrite.Parameters.Add("@idcost_group", System.Data.SqlDbType.BigInt);
                        cmdWrite.Parameters.Add("@idcost_code", System.Data.SqlDbType.Int);
                        cmdWrite.Parameters.Add("@description", System.Data.SqlDbType.VarChar);
                        cmdWrite.Parameters.Add("@idCat_type", System.Data.SqlDbType.Int);
                        cmdWrite.Parameters.Add("@Deleted", System.Data.SqlDbType.SmallInt);
                        cmdWrite.Parameters.Add("@update_count", System.Data.SqlDbType.Int);
                        cmdWrite.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime);
                        cmdWrite.Parameters.Add("@update_user", System.Data.SqlDbType.Int);

                        cmdWrite.Prepare();
                        for (int i = 0; i < dtCostGroupSettings.Rows.Count; i++)
                        {
                            // "SSN","First Name","Last Name","Middle Initial","Address 1","Address 2","City","State","Zip Code","Telephone 1","Gender","Race / Ethnicity","EEO-1 Category","Birthdate","Hire Date","Re-Hire Date","Service Date","Date Terminated","Misc 4 Info","Misc 1 Info","Misc 2 Info","Misc 3 Info","Union Code","State","State","Eligible for Rehire","I9 Exp Date","Term Reason Code","Status","Pay Rate","Workers Comp Code","Department","Team / Area","Work Type"
                            if (dtCostGroupSettings.Columns.Contains("idcost_group"))
                                cmdWrite.Parameters["@idcost_group"].Value = dtCostGroupSettings.Rows[i]["idcost_group"];
                            else
                                cmdWrite.Parameters["@idcost_group"].Value = dtCostGroupSettings.Rows[i]["cost_group_id"];
                            cmdWrite.Parameters["@idcost_code"].Value = idCost_code;
                            cmdWrite.Parameters["@description"].Value = strDescription;
                            if (dtCostGroupSettings.Columns.Contains("idCat_type"))
                                cmdWrite.Parameters["@idCat_type"].Value = dtCostGroupSettings.Rows[i]["idCat_type"];
                            else
                                cmdWrite.Parameters["@idCat_type"].Value = dtCostGroupSettings.Rows[i]["Cat_Type_Id"];
                            cmdWrite.Parameters["@Deleted"].Value = 0;
                            cmdWrite.Parameters["@update_count"].Value = 0;
                            cmdWrite.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                            cmdWrite.Parameters["@update_user"].Value = nCapsPayUserId;
                            cmdWrite.Prepare();
                            cmdWrite.ExecuteNonQuery();
                        }
                        cmdWrite.Connection.Close();
                        WriteConnection.Close();
                    }
                }
            }
        }


        public DataTable GetCostGroupSettings(string strProject)
        {
            try
            {
                int idProject = Convert.ToInt32(strProject);
                return (GetCostGroupSettings(idProject));
            }
            catch(Exception ex9)
            {
                return null;
            }
        }

        public DataTable GetCostGroupSettings(int idProject)
        {
            /*
             * 1. insert row in cc_cost_code
             * 2. get id() of new row from cc_cost_code
             * 3. get cl_client.idcost_group
             * 3. insert row in cc_cost_group_detail (foreign keys: cc_cat_type.cat_type, cc_overhead_type.overhead_type)
             */
            DataTable dtCostGroupSettings = new DataTable();

            String strSelect = " SELECT COALESCE(p.idTracking_key_set, c.idTracking_key_set) idTracking_key_set, " +
                                " COALESCE( p.idcost_group, c.idcost_group) idcost_group, c.idEor, cg.cost_group, cg.acct_type, " +
                                " cgd.idCat_type, p.idProject, c.idClient " +
                                " FROM cl_client c  " +
                                " LEFT JOIN cl_project p  ON c.idClient = p.idClient " +
                                "   AND c.Deleted = 0 " +
                                "   AND p.Deleted = 0  " +
                                " LEFT JOIN cc_cost_group cg ON COALESCE( p.idcost_group, c.idcost_group) = cg.idcost_group " +
                                "   AND cg.Deleted = 0 " +
                                " LEFT JOIN cc_cost_group_detail cgd ON cgd.idcost_group = cg.idcost_group  " +
                                "   AND cgd.Deleted = 0 " +
                                " WHERE " +
                                "  p.idProject=@idProject ";

            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if (this.ReadServer.Trim().Length == 0)
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            // System.Console.ReadLine("connection open\n");
           System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
            cmd.Connection = ReadConnection;

            ReadConnection.Open();
            if (ReadConnection.State == ConnectionState.Open)
            {
                String strQuery = strSelect.Replace("@idProject", idProject.ToString());
                cmd.CommandText = strQuery;
                cmd.CommandType = CommandType.Text;
                cmd.CommandTimeout = 900;
                // cmd.CommandType = CommandType.StoredProcedure;
                cmd.Prepare();
                System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                if (reader.HasRows)
                {
                    dtCostGroupSettings.Load(reader);
                }
                reader.Close();
            }
            ReadConnection.Close();
            return (dtCostGroupSettings);
        }

        public void AddCustomerProductionNumbersToCapsPay(DataTable dtInput)
        {
            /*
             * 1. insert row in cl_client_prod_job_num
             * 2. get id() of new row from cl_client_prod_job_num.idclient_prod_job_num
             */
        }


        public void AddEmployeeAddressToMasterFile(DataTable dtInput)
        {
                // go through interface upload table
                // check eo_eor_employee_address
                // 123345 Main Street, Anywhere, US  10029
                // street number, streen name tokens
                // city, state, zip code tokens







        }




        public void AddError(int nBatchId, String strReference, String strErrorMessage, String strAddedOn, int nId, String strTableName, String strSortOrder)
        {
            CreateErrorOutputTable();
            DataRow drNew = m_Errors.NewRow();
            drNew["nbatchid"] = nBatchId;
            drNew["creference"] = strReference;
            drNew["cdescript"] = strErrorMessage;
            drNew["dadded_on"] = strAddedOn;
            drNew["id"] = nId;
            drNew["ctablename"] = strTableName;
            drNew["csortorder"] = strSortOrder;
            m_Errors.Rows.Add(drNew);
//            m_Errors.ImportRow(drNew);
        }

        public void AddMissingPerfTypesToErrorLog(DataTable dtInput)
        {
            if (dtInput.Columns.Contains("occupation_status"))
            {
                for (int i = 0; i < dtInput.Rows.Count; i++)
                {

                    String strToken = dtInput.Rows[i]["occupation_status"].ToString().Trim();
                    if (!String.IsNullOrEmpty(strToken))
                    {
                        AddError(1, strToken,strToken, "2013-12-17", 0, "", "");
                    }
                }

            }
        }


        public DataTable AddMissingColumnsToTimecards(DataTable dtInput)
        {
            DataTable dtOutput = new DataTable();
            dtOutput = dtInput.Copy();
            if (!dtOutput.Columns.Contains("cempno")) dtOutput.Columns.Add("cempno", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("scale_rate")) dtOutput.Columns.Add("scale_rate", Type.GetType("System.Decimal"));
            // if (!dtOutput.Columns.Contains("nunits")) dtOutput.Columns.Add("nunits", Type.GetType("System.Decimal"));
            if (!dtOutput.Columns.Contains("work_units")) dtOutput.Columns.Add("work_units", Type.GetType("System.Decimal"));
            if (!dtOutput.Columns.Contains("pay_period")) dtOutput.Columns.Add("pay_period", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("idContract")) dtOutput.Columns.Add("idContract", Type.GetType("System.Int32"));
            if (!dtOutput.Columns.Contains("idClient")) dtOutput.Columns.Add("idClient", Type.GetType("System.Int32"));
            if (!dtOutput.Columns.Contains("Client_Name")) dtOutput.Columns.Add("Client_Name", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("idProject")) dtOutput.Columns.Add("idProject", Type.GetType("System.Int32"));
            if (!dtOutput.Columns.Contains("contract_name")) dtOutput.Columns.Add("contract_name", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("Proj_Name")) dtOutput.Columns.Add("Proj_Name", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("earnings_code")) dtOutput.Columns.Add("earnings_code", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("performance_type")) dtOutput.Columns.Add("performance_type", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("worker_comp_type")) dtOutput.Columns.Add("worker_comp_type", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("Description")) dtOutput.Columns.Add("Description", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("FileName")) dtOutput.Columns.Add("FileName", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("home_address_1")) dtOutput.Columns.Add("home_address_1", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("home_address_2")) dtOutput.Columns.Add("home_address_2", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("home_city")) dtOutput.Columns.Add("home_city", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("home_state")) dtOutput.Columns.Add("home_state", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("home_zip")) dtOutput.Columns.Add("home_zip", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("home_country")) dtOutput.Columns.Add("home_country", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("work_state")) dtOutput.Columns.Add("work_state", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("work_zip")) dtOutput.Columns.Add("work_zip", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("work_country")) dtOutput.Columns.Add("work_country", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("project_city")) dtOutput.Columns.Add("project_city", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("project_state")) dtOutput.Columns.Add("project_state", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("project_zip")) dtOutput.Columns.Add("project_zip", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("project_country")) dtOutput.Columns.Add("project_country", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("employee_status")) dtOutput.Columns.Add("employee_status", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("project_location_status")) dtOutput.Columns.Add("project_location_status", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("occupation_status")) dtOutput.Columns.Add("occupation_status", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("input_format")) dtOutput.Columns.Add("input_format", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("union_code")) dtOutput.Columns.Add("union_code", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("idClient_prod_job_num")) dtOutput.Columns.Add("idClient_prod_job_num", Type.GetType("System.Int32"));
            if (!dtOutput.Columns.Contains("client_production_job_description")) dtOutput.Columns.Add("client_production_job_description", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("work_start_date")) dtOutput.Columns.Add("work_start_date", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("work_end_date")) dtOutput.Columns.Add("work_end_date", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("week_start_date")) dtOutput.Columns.Add("week_start_date", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("week_end_date")) dtOutput.Columns.Add("week_end_date", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("serial_date_counter")) dtOutput.Columns.Add("serial_date_counter", Type.GetType("System.Int32"));
            if (!dtOutput.Columns.Contains("idcost_code")) dtOutput.Columns.Add("idcost_code", Type.GetType("System.Int32"));
            if (!dtOutput.Columns.Contains("cost_code_description")) dtOutput.Columns.Add("cost_code_description", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("cost_code")) dtOutput.Columns.Add("cost_code", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("SSN")) dtOutput.Columns.Add("SSN", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("EmployeeID")) dtOutput.Columns.Add("EmployeeID", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("cempno")) dtOutput.Columns.Add("cempno", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("loc_code")) dtOutput.Columns.Add("loc_code", Type.GetType("System.String"));
            if (!dtOutput.Columns.Contains("idEor")) dtOutput.Columns.Add("idEor", Type.GetType("System.Int32"));
            System.Console.WriteLine("RenameColumnHeaders()\n");
            for (int j = 0; j < dtOutput.Columns.Count; j++)
            {
                //System.Console.WriteLine("{0}. {1}\n", j, dtOutput.Columns[j].ToString());
            }
            return dtOutput;
        }

        public void UploadEmployeeInfoCapsPayFormat(DataTable dtIn)
        {
            this.InputTable = dtIn;
            this.BatchId = CreateCapsPayBatchHeaderRecord();

            // ////////////////// //
            // 2013-08-12 testing //
            // ////////////////// //
            try
            {
                this.CreateEmployeeUploadCapsPayFormat();
            }
            catch (Exception ex11)
            {
                System.Console.WriteLine("UploadEmployeeInfoCapsPayFormat() {0}", ex11.Message.ToString());
            }
            this.CapsPayInvokeImporter();
        }

        public void UploadEmployeeInfoCapsPayFormatNoTimecards(DataTable dtIn, String strFormat)
        {
            this.InputTable = dtIn.Copy();
            this.BatchId = CreateCapsPayBatchHeaderRecord();
            // this.InputTable = this.EmployeeList;
            // ////////////////// //
            // 2013-08-12 testing //
            // ////////////////// //
            try
            {
                if (strFormat.Equals("csv", StringComparison.InvariantCultureIgnoreCase))
                    this.CreateEmployeeUploadCSVFormat();
                else 
                    this.CreateEmployeeUploadCapsPayFormat();
            }
            catch (Exception ex11)
            {
                System.Console.WriteLine("UploadEmployeeInfoCapsPayFormatNoTimecards {0}", ex11.Message.ToString());
            }
            this.CapsPayInvokeImporter();
        }

        public void UploadEmployeeInfoCapsPayFormatNoTimecards(DataTable dtIn)
        {
            this.InputTable = dtIn;
            this.BatchId = CreateCapsPayBatchHeaderRecord();
            this.InputTable = this.EmployeeList;
            // ////////////////// //
            // 2013-08-12 testing //
            // ////////////////// //
            try
            {
                this.CreateEmployeeUploadCapsPayFormat();
            }
            catch (Exception ex11)
            {
                System.Console.WriteLine("UploadEmployeeInfoCapsPayFormatNoTimecards {0}", ex11.Message.ToString());
            }
            this.CapsPayInvokeImporter();
        }

        public void ValidateWorkStartWorkEndDates(DataTable dtIn)
        {
            // 2015-11-06
            Boolean bUpdated = false;
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            int iDaysBefore = appSettings.WorkStartDatePriorDays;
            int iDaysAfter = appSettings.WorkEndDateForwardDays;
            DateTime dtBefore = DateTime.Now.AddDays(-iDaysBefore);
            DateTime dtNow = DateTime.Now;
            DateTime dtAfter = DateTime.Now.AddDays(iDaysAfter);
            DateTime dtWorkStartDate = new DateTime();
            DateTime dtWorkEndDate = new DateTime();
            String strWorkStartColumn = "work_start_date";
            String strWorkEndColumn = "work_end_date";

            if (dtIn != null)
            {
                if (!ColumnExists(dtIn, strWorkStartColumn))
                {
                    // log error that work_start_date column does not exist
                    AddError(1, "column missing", strWorkStartColumn + " column does not exist", DateTime.Now.ToString("yyyy-MM-dd hh:mm:ss"), 0, "", "");
                }
                else if (!ColumnExists(dtIn, strWorkEndColumn))
                {
                    // log error that work_end_date column does not exist
                    AddError(1, "column missing", strWorkEndColumn + " column does not exist", DateTime.Now.ToString("yyyy-MM-dd hh:mm:ss"), 0, "", "");
                }
                else
                {
                    for (int i = 0; i < dtIn.Rows.Count; i++)
                    {
                        try
                        {
                            dtWorkStartDate = DateTime.Parse(dtIn.Rows[i][strWorkStartColumn].ToString());
                            if (dtWorkStartDate.CompareTo(dtBefore) < 0)
                            {
                                // log error: work start date is before limit
                                AddError(1, dtIn.Rows[i]["ssn"].ToString(), dtIn.Rows[i]["ssn"].ToString() + " : row #" + (i + 1).ToString() + ", " + "work start date (" + dtWorkStartDate.ToString("MM/dd/yyyy") + ") is 6 months before the current date (" + DateTime.Now.ToString("MM/dd/yyyy") + "). Please verify. ", DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"),  0, "", "");
                            }
                            if (dtWorkStartDate.CompareTo(dtAfter) > 0)
                            {
                                // log error: work start date is before limit
                                AddError(1, dtIn.Rows[i]["ssn"].ToString(), dtIn.Rows[i]["ssn"].ToString() + " : row #" + (i + 1).ToString() + ", " + "work start date (" + dtWorkStartDate.ToString("MM/dd/yyyy") + ") is 6 months after the current date (" + DateTime.Now.ToString("MM/dd/yyyy") + "). Please verify. ", DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"), 0, "", "");
                            }
                        }
                        catch (Exception ex99)
                        {
                            AddError(1, dtIn.Rows[i]["ssn"].ToString(), dtIn.Rows[i]["ssn"].ToString() + " : work_start_date: row #" + (i + 1).ToString() + ": " + ex99.Message, DateTime.Now.ToString("yyyy-MM-dd hh:mm:ss"), 0, "", "");
                        }
                        try
                        {
                            if (dtIn.Rows[i][strWorkEndColumn].ToString().TrimEnd().Length == 0)
                            {
                                dtIn.Rows[i][strWorkEndColumn] = dtIn.Rows[i][strWorkStartColumn];
                                bUpdated = true;
                            }
                            dtWorkEndDate = DateTime.Parse(dtIn.Rows[i][strWorkEndColumn].ToString());
                            if (dtWorkEndDate.CompareTo(dtBefore) < 0)
                            {
                                // log error: work start date is before limit
                                // AddError(1, dtIn.Rows[i]["ssn"].ToString(), "row #" + (i + 1).ToString() + ", " + "work end " + dtWorkEndDate.ToString("MM/dd/yyyy") + " is after " + dtAfter.ToString("MM/dd/yyyy"), DateTime.Now.ToString("yyyy-MM-dd hh:mm:ss"), 0, "", "");
                                AddError(1, dtIn.Rows[i]["ssn"].ToString(), dtIn.Rows[i]["ssn"].ToString() + " : row #" + (i + 1).ToString() + ", " + "work end date (" + dtWorkEndDate.ToString("MM/dd/yyyy") + ") is 6 months before the current date (" + DateTime.Now.ToString("MM/dd/yyyy") + "). Please verify. ", DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"), 0, "", "");
                            }
                            if (dtWorkEndDate.CompareTo(dtAfter) > 0)
                            {
                                // log error: work start date is before limit
                                // AddError(1, dtIn.Rows[i]["ssn"].ToString(), "row #" + (i + 1).ToString() + ", " + "work end " + dtWorkEndDate.ToString("MM/dd/yyyy") + " is after " + dtAfter.ToString("MM/dd/yyyy"), DateTime.Now.ToString("yyyy-MM-dd hh:mm:ss"), 0, "", "");
                                AddError(1, dtIn.Rows[i]["ssn"].ToString(), dtIn.Rows[i]["ssn"].ToString() + " : row #" + (i + 1).ToString() + ", " + "work end date (" + dtWorkEndDate.ToString("MM/dd/yyyy") + ") is 6 months after the current date (" + DateTime.Now.ToString("MM/dd/yyyy") + "). Please verify. ", DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"), 0, "", "");
                            }
                        }
                        catch (Exception ex99)
                        {
                            AddError(1, dtIn.Rows[i]["ssn"].ToString(), dtIn.Rows[i]["ssn"].ToString() + " : work_end_date: row #" + (i + 1).ToString() + ": " + ex99.Message, DateTime.Now.ToString("yyyy-MM-dd hh:mm:ss"), 0, "", "");
                        }
                    }
                    if (bUpdated == true) dtIn.AcceptChanges();
                }
            }
        }

        public DataTable BuildOccCodeMappingTable(DataTable dtInput, DataTable dtContracts)
        {
            // dtInput: need columns:  occ_code_in, idContract
            // dtContracts: need columns: idContract, contract_description
            // dtOutput:  idContract, occ_code_in, occ_code_out

            DataTable dtOutput = new DataTable();




            return (dtOutput);

        }





        public void CreateEmployeeUploadCapsPayFormat()
        {
            //DataTable dtInput = (DataTable)dgvExcelData.DataSource;
            DataTable dtInput = this.InputTable;
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
            if (WriteServer.Trim().Length == 0)
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
            }
            else
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId).Replace("{pwd}", this.WritePassword);
            }

            WriteConnection.Open();

//            System.Console.WriteLine("Employee CPFormat row count={0}\n", dtInput.Rows.Count);

            if (WriteConnection.State == ConnectionState.Open)
            {
               System.Data.SqlClient.SqlCommand cmdWrite = new System.Data.SqlClient.SqlCommand();
                cmdWrite.Connection = WriteConnection;
                cmdWrite.CommandType = CommandType.Text;
                //cmdWrite.CommandText = "INSERT INTO vi_CAPSCSVInterface_batch (file_name, description, Client_Name, Proj_Name, create_datetime) VALUES (@file_name, @description, @Client_Name, @Proj_Name, @create_datetime)";

                cmdWrite.CommandText = "INSERT INTO vi_interface_employee ( " +
                    "idinterface_batch, ssn, first_name, last_name, middle_initial, " +
                    " employee_type, fed_id, corp_name, birth_date, address_1, " +
                    " address_2, city, state, zip, phone, " +
                    " gender, ethnicity, EEO1_class, hire_date, rehire_date, " +
                    " service_date, term_date, union_id, tax_state, eligible_for_rehire, " +
                    " marital_status, num_allowances, idEmployee, idProject_employee, ideor_employee, " +
                    " ideor_loan_out_corp, Deleted, status, msg, update_count, create_datetime, update_datetime, update_user)" + //, update_datetime, update_user )" +
                    " VALUES ( " +
                    " @idinterface_batch, @ssn, @first_name, @last_name, @middle_initial, " +
                    " @employee_type, @fed_id, @corp_name, @birth_date, @address_1, " +
                    " @address_2, @city, @state, @zip, @phone, " +
                    " @gender, @ethnicity, @EEO1_class, @hire_date, @rehire_date, " +
                    " @service_date, @term_date, @union_id, @tax_state, @eligible_for_rehire, " +
                    " @marital_status, @num_allowances, @idEmployee, @idProject_employee, @ideor_employee, " +
                    " @ideor_loan_out_corp, @Deleted, @status, @msg, @update_count, @create_datetime, @update_datetime, @update_user)"; // , @update_datetime, @update_user )";

                cmdWrite.CommandText = "INSERT INTO vi_interface_employee ( " +
                    "idinterface_batch, ssn, first_name, last_name, middle_initial, " +
                    " employee_type, fed_id, corp_name, address_1, " +
                    " address_2, city, state, zip, phone, " +
                    " gender, ethnicity, EEO1_class, birth_date, hire_date, rehire_date, " +
                    " union_id, tax_state, eligible_for_rehire, service_date, term_date, " +
                    " marital_status, num_allowances, idEmployee, idProject_employee, ideor_employee, " +
                    " ideor_loan_out_corp, Deleted, status, msg, update_count, create_datetime, update_datetime, update_user)" + //, update_datetime, update_user )" +
                    " VALUES ( " +
                    " @idinterface_batch, @ssn, @first_name, @last_name, @middle_initial, " +
                    " @employee_type, @fed_id, @corp_name, @address_1, " +
                    " @address_2, @city, @state, @zip, @phone, " +
                    " @gender, @ethnicity, @EEO1_class,  @birth_date, @hire_date, @rehire_date, " +
                    " @union_id, @tax_state, @eligible_for_rehire, @service_date, @term_date, " +
                    " @marital_status, @num_allowances, @idEmployee, @idProject_employee, @ideor_employee, " +
                    " @ideor_loan_out_corp, @Deleted, @status, @msg, @update_count, @create_datetime, @update_datetime, @update_user)"; // , @update_datetime, @update_user )";

                if (this.SchemaFormat.Equals("Column_Name_Id"))
                {
                    cmdWrite.CommandText = "INSERT INTO CapsPay.vi_interface_employee ( " +
                        " interface_batch_id, ssn, first_name, last_name, middle_initial, " +
                        " employee_type, fed_id, corp_name, address_1, " +
                        " address_2, city, state, zip, phone, " +
                        " gender, ethnicity, EEO1_class, birth_date, hire_date, rehire_date, " +
                        " union_id, tax_state, eligible_for_rehire, service_date, term_date, " +
                        " marital_status, num_allowances, Employee_Id, Project_employee_Id, eor_employee_Id, " +
                        " eor_loan_out_corp_Id, Is_Deleted, status, msg, update_count, created_on, updated_on, updated_by)" + //, update_datetime, update_user )" +
                        " VALUES ( " +
                        " @idinterface_batch, @ssn, @first_name, @last_name, @middle_initial, " +
                        " @employee_type, @fed_id, @corp_name, @address_1, " +
                        " @address_2, @city, @state, @zip, @phone, " +
                        " @gender, @ethnicity, @EEO1_class,  @birth_date, @hire_date, @rehire_date, " +
                        " @union_id, @tax_state, @eligible_for_rehire, @service_date, @term_date, " +
                        " @marital_status, @num_allowances, @idEmployee, @idProject_employee, @ideor_employee, " +
                        " @ideor_loan_out_corp, @Deleted, @status, @msg, @update_count, @create_datetime, @update_datetime, @update_user)"; // , @update_datetime, @update_user )";

                }
                cmdWrite.Parameters.Add("@idinterface_batch", System.Data.SqlDbType.BigInt);
                cmdWrite.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar, 11);
                cmdWrite.Parameters.Add("@first_name", System.Data.SqlDbType.VarChar, 20);
                cmdWrite.Parameters.Add("@last_name", System.Data.SqlDbType.VarChar, 20);
                cmdWrite.Parameters.Add("@middle_initial", System.Data.SqlDbType.VarChar, 2);
                cmdWrite.Parameters.Add("@employee_type", System.Data.SqlDbType.VarChar, 2);
                cmdWrite.Parameters.Add("@fed_id", System.Data.SqlDbType.VarChar, 11);
                cmdWrite.Parameters.Add("@corp_name", System.Data.SqlDbType.VarChar, 11);
                cmdWrite.Parameters.Add("@birth_date", System.Data.SqlDbType.VarChar, 10);
                cmdWrite.Parameters.Add("@address_1", System.Data.SqlDbType.VarChar, 40);
                cmdWrite.Parameters.Add("@address_2", System.Data.SqlDbType.VarChar, 40);
                cmdWrite.Parameters.Add("@city", System.Data.SqlDbType.VarChar, 30);
                cmdWrite.Parameters.Add("@state", System.Data.SqlDbType.VarChar, 2);
                cmdWrite.Parameters.Add("@zip", System.Data.SqlDbType.VarChar, 10);
                cmdWrite.Parameters.Add("@phone", System.Data.SqlDbType.VarChar, 20);
                cmdWrite.Parameters.Add("@gender", System.Data.SqlDbType.VarChar, 1);
                cmdWrite.Parameters.Add("@ethnicity", System.Data.SqlDbType.VarChar, 1);
                cmdWrite.Parameters.Add("@EEO1_class", System.Data.SqlDbType.VarChar, 3);
                cmdWrite.Parameters.Add("@hire_date", System.Data.SqlDbType.VarChar, 10);
                cmdWrite.Parameters.Add("@rehire_date", System.Data.SqlDbType.Date, 10);
                cmdWrite.Parameters.Add("@service_date", System.Data.SqlDbType.Date, 10);
                cmdWrite.Parameters.Add("@term_date", System.Data.SqlDbType.Date, 10);
                cmdWrite.Parameters.Add("@union_id", System.Data.SqlDbType.VarChar, 10);
                cmdWrite.Parameters.Add("@tax_state", System.Data.SqlDbType.VarChar, 2);
                cmdWrite.Parameters.Add("@eligible_for_rehire", System.Data.SqlDbType.VarChar, 1);
                cmdWrite.Parameters.Add("@marital_status", System.Data.SqlDbType.VarChar, 2);
                cmdWrite.Parameters.Add("@num_allowances", System.Data.SqlDbType.SmallInt);
                cmdWrite.Parameters.Add("@idEmployee", System.Data.SqlDbType.BigInt);
                cmdWrite.Parameters.Add("@idProject_employee", System.Data.SqlDbType.BigInt);
                cmdWrite.Parameters.Add("@ideor_employee", System.Data.SqlDbType.BigInt);
                cmdWrite.Parameters.Add("@ideor_loan_out_corp", System.Data.SqlDbType.BigInt);
                cmdWrite.Parameters.Add("@Deleted", System.Data.SqlDbType.SmallInt);
                cmdWrite.Parameters.Add("@status", System.Data.SqlDbType.VarChar, 14);
                cmdWrite.Parameters.Add("@msg", System.Data.SqlDbType.VarChar, 255);
                cmdWrite.Parameters.Add("@update_count", System.Data.SqlDbType.Int);
                cmdWrite.Parameters.Add("@create_datetime", System.Data.SqlDbType.DateTime);
                cmdWrite.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime);
                cmdWrite.Parameters.Add("@update_user", System.Data.SqlDbType.Int);

                //cmdWrite.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime);
                //cmdWrite.Parameters.Add("@update_user", System.Data.SqlDbType.BigInt);
                //cmdWrite.Parameters.Add("@file_name", System.Data.SqlDbType.VarChar).Value = tbxExcelSpreadsheetToImport.Text;
                //cmdWrite.Parameters.Add("@description", System.Data.SqlDbType.VarChar).Value = strDescription;
                //cmdWrite.Parameters.Add("@Client_Name", System.Data.SqlDbType.VarChar).Value = tbxCustNo.Text;
                //cmdWrite.Parameters.Add("@Proj_Name", System.Data.SqlDbType.VarChar).Value = tbxJobNo.Text;
                //string strNow = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                //cmdWrite.Parameters.Add("@create_datetime", System.Data.SqlDbType.DateTime).Value = strNow;
                cmdWrite.Prepare();
                for (int i = 0; i < dtInput.Rows.Count; i++)
                {
                    // "SSN","First Name","Last Name","Middle Initial","Address 1","Address 2","City","State","Zip Code","Telephone 1","Gender","Race / Ethnicity","EEO-1 Category","Birthdate","Hire Date","Re-Hire Date","Service Date","Date Terminated","Misc 4 Info","Misc 1 Info","Misc 2 Info","Misc 3 Info","Union Code","State","State","Eligible for Rehire","I9 Exp Date","Term Reason Code","Status","Pay Rate","Workers Comp Code","Department","Team / Area","Work Type"

                    cmdWrite.Parameters["@idinterface_batch"].Value = BatchId;
                    cmdWrite.Parameters["@ssn"].Value = dtInput.Rows[i]["SSN"].ToString().Replace("-", "").Trim();
                    if (dtInput.Columns.Contains("last_name"))
                    {
                        cmdWrite.Parameters["@last_name"].Value = dtInput.Rows[i]["last_name"].ToString().Trim();
                    }
                    else if (dtInput.Columns.Contains("Last Name"))
                    {
                        cmdWrite.Parameters["@last_name"].Value = dtInput.Rows[i]["Last Name"].ToString().Trim();
                    }

                    if (dtInput.Columns.Contains("first_name"))
                    {
                        cmdWrite.Parameters["@first_name"].Value = dtInput.Rows[i]["first_name"].ToString().Trim();
                    }
                    else if (dtInput.Columns.Contains("First Name"))
                    {
                        cmdWrite.Parameters["@first_name"].Value = dtInput.Rows[i]["First Name"].ToString().Trim();
                    }

                    if (dtInput.Columns.Contains("middle_initial"))
                    {
                        cmdWrite.Parameters["@middle_initial"].Value = dtInput.Rows[i]["middle_initial"].ToString().Trim();
                    }
                    else if (dtInput.Columns.Contains("Middle Initial"))
                    {
                        cmdWrite.Parameters["@middle_initial"].Value = "" + dtInput.Rows[i]["Middle Initial"].ToString().Trim();
                    }

                    if (dtInput.Columns.Contains("employee_type"))
                    {
                        cmdWrite.Parameters["@employee_type"].Value = dtInput.Rows[i]["employee_type"].ToString().Trim();
                    }
                    else if (dtInput.Columns.Contains("Employee Type"))
                    {
                        cmdWrite.Parameters["@employee_type"].Value = "" + dtInput.Rows[i]["Employee Type"].ToString().Trim();
                    }


                    if (dtInput.Columns.Contains("corp_fed_id"))
                        cmdWrite.Parameters["@fed_id"].Value = dtInput.Rows[i]["corp_fed_id"].ToString().Trim(); // dtInput.Rows[i]["cfedid"].ToString();
                    else if (dtInput.Columns.Contains("federal_id"))
                        cmdWrite.Parameters["@fed_id"].Value = dtInput.Rows[i]["federal_id"].ToString().Trim(); // dtInput.Rows[i]["cfedid"].ToString();
                    else
                        cmdWrite.Parameters["@fed_id"].Value = "";
                    if (dtInput.Columns.Contains("corp_name"))
                        cmdWrite.Parameters["@corp_name"].Value = dtInput.Rows[i]["corp_name"].ToString().Trim(); // dtInput.Rows[i]["corp_name"].ToString();
                    else if (dtInput.Columns.Contains("loan_out"))
                        cmdWrite.Parameters["@corp_name"].Value = dtInput.Rows[i]["loan_out"].ToString().Trim(); // dtInput.Rows[i]["corp_name"].ToString();
                    else 
                        cmdWrite.Parameters["@corp_name"].Value = "";

                    if (dtInput.Columns.Contains("address_1"))
                    {
                        cmdWrite.Parameters["@address_1"].Value = dtInput.Rows[i]["address_1"].ToString().Trim();
                    }
                    else if (dtInput.Columns.Contains("Address 1"))
                    {
                        cmdWrite.Parameters["@address_1"].Value = "" + dtInput.Rows[i]["Address 1"].ToString().Trim();
                    }

                    if (dtInput.Columns.Contains("address_2"))
                    {
                        cmdWrite.Parameters["@address_2"].Value = dtInput.Rows[i]["address_2"].ToString().Trim();
                    }
                    else if (dtInput.Columns.Contains("Address 2"))
                    {
                        cmdWrite.Parameters["@address_2"].Value = "" + dtInput.Rows[i]["Address 2"].ToString().Trim();
                    }

                    if (dtInput.Columns.Contains("city"))
                    {
                        cmdWrite.Parameters["@city"].Value = dtInput.Rows[i]["city"].ToString().Trim();
                    }
                    else if (dtInput.Columns.Contains("City"))
                    {
                        cmdWrite.Parameters["@city"].Value = "" + dtInput.Rows[i]["City"].ToString().Trim();
                    }


                    if (dtInput.Columns.Contains("state"))
                    {
                        cmdWrite.Parameters["@state"].Value = "" + dtInput.Rows[i]["state"].ToString().Trim();
                    }
                    else if (dtInput.Columns.Contains("State"))
                    {
                        cmdWrite.Parameters["@state"].Value = "" + dtInput.Rows[i]["State"].ToString().Trim();
                    }
                    else if (dtInput.Columns.Contains("province"))
                    {
                        cmdWrite.Parameters["@state"].Value = "" + dtInput.Rows[i]["province"].ToString().Trim();
                    }
                    else if (dtInput.Columns.Contains("Province"))
                    {
                        cmdWrite.Parameters["@state"].Value = "" + dtInput.Rows[i]["Province"].ToString().Trim();
                    }


                    if (dtInput.Columns.Contains("zip"))
                        cmdWrite.Parameters["@zip"].Value = "" + dtInput.Rows[i]["zip"].ToString().Trim().PadRight(10).Substring(0, 5);
                    else if (dtInput.Columns.Contains("Zip"))
                        cmdWrite.Parameters["@zip"].Value = "" + dtInput.Rows[i]["Zip"].ToString().Trim().PadRight(10).Substring(0, 5);
                    else if (dtInput.Columns.Contains("zip_code"))
                        cmdWrite.Parameters["@zip"].Value = "" + dtInput.Rows[i]["zip_code"].ToString().Trim().PadRight(10).Substring(0, 5);
                    else if (dtInput.Columns.Contains("zip code"))
                        cmdWrite.Parameters["@zip"].Value = "" + dtInput.Rows[i]["zip code"].ToString().Trim().PadRight(10).Substring(0, 5);
                    else if (dtInput.Columns.Contains("Zip Code"))
                        cmdWrite.Parameters["@zip"].Value = "" + dtInput.Rows[i]["Zip Code"].ToString().Trim().PadRight(10).Substring(0, 5);
                    else if (dtInput.Columns.Contains("postal_code"))
                        cmdWrite.Parameters["@zip"].Value = "" + dtInput.Rows[i]["postal_code"].ToString().Trim().PadRight(10).Substring(0, 5);
                    else if (dtInput.Columns.Contains("postal code"))
                        cmdWrite.Parameters["@zip"].Value = "" + dtInput.Rows[i]["postal code"].ToString().Trim().PadRight(10).Substring(0, 5);
                    else if (dtInput.Columns.Contains("Postal Code"))
                        cmdWrite.Parameters["@zip"].Value = "" + dtInput.Rows[i]["Postal Code"].ToString().Trim().PadRight(10).Substring(0, 5);
                    else
                        cmdWrite.Parameters["@zip"].Value = "";


                    if (dtInput.Columns.Contains("phone1"))
                        cmdWrite.Parameters["@phone"].Value = "" + dtInput.Rows[i]["phone1"].ToString().Trim();
                    else if (dtInput.Columns.Contains("phone 1"))
                        cmdWrite.Parameters["@phone"].Value = "" + dtInput.Rows[i]["phone 1"].ToString().Trim();
                    else if (dtInput.Columns.Contains("Phone 1"))
                        cmdWrite.Parameters["@phone"].Value = "" + dtInput.Rows[i]["Phone 1"].ToString().Trim();
                    else if (dtInput.Columns.Contains("phone"))
                        cmdWrite.Parameters["@phone"].Value = "" + dtInput.Rows[i]["phone"].ToString().Trim();
                    else
                        cmdWrite.Parameters["@phone"].Value = "";

                    if (dtInput.Columns.Contains("gender"))
                    {
                        cmdWrite.Parameters["@gender"].Value = "" + dtInput.Rows[i]["gender"].ToString().Trim();
                    }
                    else if (dtInput.Columns.Contains("Gender"))
                    {
                        cmdWrite.Parameters["@gender"].Value = "" + dtInput.Rows[i]["Gender"].ToString().Trim();
                    }

                    if (dtInput.Columns.Contains("ethnicity"))
                    {
                        cmdWrite.Parameters["@ethnicity"].Value = "" + dtInput.Rows[i]["ethnicity"].ToString().Trim();
                    }
                    else if (dtInput.Columns.Contains("Ethnicity"))
                    {
                        cmdWrite.Parameters["@ethnicity"].Value = "" + dtInput.Rows[i]["Ethnicity"].ToString().Trim();
                    }

                        if (dtInput.Columns.Contains("EEO-1 Category"))
                        {
                            cmdWrite.Parameters["@EEO1_class"].Value = "" + dtInput.Rows[i]["EEO-1 Category"].ToString().Trim();
                        }
                        else
                        {
                            cmdWrite.Parameters["@EEO1_class"].Value = "";
                        }


                    /*
                      
                      
                    cmdWrite.Parameters["@birth_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["birth_date"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                     */
                    if (dtInput.Columns.Contains("birth_date"))
                    {
                        try
                        {
                            cmdWrite.Parameters["@birth_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["birth_date"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@birth_date"].Value = "1900-01-01 00:00:00";
                            System.Console.WriteLine("birth Date format");
                        }
                    }
                    else if (dtInput.Columns.Contains("Birthdate"))
                    {
                        try
                        {
                            cmdWrite.Parameters["@birth_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["Birthdate"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@birth_date"].Value = "1900-01-01 00:00:00";
                            System.Console.WriteLine("birth Date format");
                        }
                    }

                    if (dtInput.Columns.Contains("hire_date"))
                    {
                        try
                        {
                            cmdWrite.Parameters["@hire_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["hire_date"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@hire_date"].Value = "1900-01-01 00:00:00";
                            System.Console.WriteLine("Hire Date format");
                        }
                    }
                    else if (dtInput.Columns.Contains("Hire Date"))
                    {
                        try
                        {
                            cmdWrite.Parameters["@hire_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["Hire Date"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@hire_date"].Value = "1900-01-01 00:00:00";
                            System.Console.WriteLine("Hire Date format");
                        }
                    }                      
                      
                    /*   */
                    if (dtInput.Columns.Contains("rehire_date"))
                    {
                        try
                        {
                            
                            cmdWrite.Parameters["@rehire_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["rehire_date"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@rehire_date"].Value = "1900-01-01 00:00:00";
                            System.Console.WriteLine("Rehire Date format");
                        }
                    }

                    if (dtInput.Columns.Contains("service_date"))
                    {
                        try
                        {
                            cmdWrite.Parameters["@service_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["service_date"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@service_date"].Value = "1900-01-01 00:00:00";
                            System.Console.WriteLine("Service Date format");
                        }
                    }
                    // "","","","","","","","","","","","","","","","","","","Misc 4 Info","Misc 1 Info","","Misc 3 Info","","","","","I9 Exp Date","Term Reason Code","","Pay Rate","Workers Comp Code","Department","Team / Area","Work Type"
                    if (dtInput.Columns.Contains("term_date"))
                    {

                        try
                        {
                            cmdWrite.Parameters["@term_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["term_date"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@term_date"].Value = "1900-01-01 00:00:00";
                            System.Console.WriteLine("Term Date format");
                        }
                    }
                    else if (dtInput.Columns.Contains("terminated_date"))
                    {

                        try
                        {
                            cmdWrite.Parameters["@term_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["terminated_date"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@term_date"].Value = "1900-01-01 00:00:00";
                            System.Console.WriteLine("Term Date format");
                        }
                    }
                    else if (dtInput.Columns.Contains("Terminated date"))
                    {

                        try
                        {
                            cmdWrite.Parameters["@term_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["Terminated date"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@term_date"].Value = "1900-01-01 00:00:00";
                            System.Console.WriteLine("Term Date format");
                        }
                    }
                    else if (dtInput.Columns.Contains("termination_date"))
                    {

                        try
                        {
                            cmdWrite.Parameters["@term_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["termination_date"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@term_date"].Value = "1900-01-01 00:00:00";
                            System.Console.WriteLine("Term Date format");
                        }
                    }                      
                    
                      
                     /* */
                    // 2013-08-12: disabled for now
                    if (dtInput.Columns.Contains("unionno"))
                    {
                        try
                        {
                            cmdWrite.Parameters["@union_id"].Value = "" + dtInput.Rows[i]["unionno"].ToString().Trim();
                        }
                        catch (Exception exCEUCPF)
                        {
                            cmdWrite.Parameters["@union_id"].Value = "NON";
                        }
                    }
                    else if (dtInput.Columns.Contains("union_id"))
                    {
                        try
                        {
                            cmdWrite.Parameters["@union_id"].Value = "" + dtInput.Rows[i]["union_id"].ToString().Trim();
                        }
                        catch (Exception exCEUCPF)
                        {
                            cmdWrite.Parameters["@union_id"].Value = "NON";
                        }
                    }
                    else
                    {
                        cmdWrite.Parameters["@union_id"].Value = "NON";
                    }
                    if (dtInput.Columns.Contains("tax_state"))
                    {
                        cmdWrite.Parameters["@tax_state"].Value = "" + dtInput.Rows[i]["tax_state"].ToString().Trim();
                    }
                    else
                    {
                        cmdWrite.Parameters["@tax_state"].Value = "" + dtInput.Rows[i]["state"].ToString().Trim();
                    }

                    if (dtInput.Columns.Contains("Eligible for Rehire"))
                    {
                        cmdWrite.Parameters["@eligible_for_rehire"].Value = dtInput.Rows[i]["Eligible for Rehire"].ToString().Trim();
                    }
                    else
                    {
                        cmdWrite.Parameters["@eligible_for_rehire"].Value = " ";
                    }
                    if (dtInput.Columns.Contains("marital_status"))
                    {
                        cmdWrite.Parameters["@marital_status"].Value = "" + dtInput.Rows[i]["marital_status"].ToString().Trim(); // dtInput.Rows[i]["cmarry"];
                    }
                    else if (dtInput.Columns.Contains("Marital Status"))
                    {
                        cmdWrite.Parameters["@marital_status"].Value = "" + dtInput.Rows[i]["Marital Status"].ToString().Trim(); // dtInput.Rows[i]["cmarry"];
                    }
                    else 
                    {
                        cmdWrite.Parameters["@marital_status"].Value = "S"; // dtInput.Rows[i]["cmarry"];
                    }

                    if (dtInput.Columns.Contains("federal_allowances"))
                    {
                        cmdWrite.Parameters["@num_allowances"].Value = dtInput.Rows[i]["federal_allowances"].ToString().Trim(); // dtInput.Rows[i]["cmarry"];; // dtInput.Rows[i]["nfallow"];
                    }
                    else
                    {
                        cmdWrite.Parameters["@num_allowances"].Value = 1; // dtInput.Rows[i]["nfallow"];
                    }

                    cmdWrite.Parameters["@idEmployee"].Value = 0; // reader[""];
                    cmdWrite.Parameters["@idProject_employee"].Value = 0; // reader[""];

                    if (dtInput.Columns.Contains("ideor_employee"))
                    {
                        cmdWrite.Parameters["@ideor_employee"].Value = dtInput.Rows[i]["ideor_employee"].ToString().Trim();
                    }
                    else
                    {
                        cmdWrite.Parameters["@ideor_employee"].Value = 0; // reader[""];
                    }
                    cmdWrite.Parameters["@ideor_loan_out_corp"].Value = 0; // reader[""];
                    cmdWrite.Parameters["@Deleted"].Value = 0;
                    if (dtInput.Columns.Contains("Status"))
                    {
                        cmdWrite.Parameters["@status"].Value = dtInput.Rows[i]["Status"].ToString();
                    }
                    else if (dtInput.Columns.Contains("status"))
                    {
                        cmdWrite.Parameters["@status"].Value = dtInput.Rows[i]["status"].ToString();
                    }
                    else
                    {
                        cmdWrite.Parameters["@status"].Value = "";
                    }
                    cmdWrite.Parameters["@msg"].Value = "";
                    cmdWrite.Parameters["@update_count"].Value = 0;
                    cmdWrite.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                    cmdWrite.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                    cmdWrite.Parameters["@update_user"].Value = nCapsPayUserId;

                    //cmdWrite.Parameters["@update_datetime"].Value = null;
                    //cmdWrite.Parameters["@update_user"].Value = null;
                    // System.Console.WriteLine("{0}:{1}\n", dtInput.Rows[i]["Last Name"], dtInput.Rows[i]["SSN"]);
                    /*
                    System.Console.WriteLine("{0}\n", cmdWrite.CommandText.ToString());
                    for (int j = 0; j < dtInput.Columns.Count; j++)
                    {
                        try
                        {
                            System.Console.WriteLine("{0} {1}", cmdWrite.Parameters[j].ToString(), cmdWrite.Parameters[j].Value.ToString());
                        }
                        catch (Exception ex9)
                        {
                            System.Console.WriteLine("Error Caught: {0}", ex9.Message.ToString() );
                            System.Console.WriteLine("Parameter #{0} Parameter name:{1}", j, cmdWrite.Parameters[j].ToString());
                        }
                    }
                    */
                    System.Console.WriteLine("");
                    try
                    {
                        if (!(cmdWrite.Parameters["@ssn"].Value.ToString().Equals("123456789")))
                        {
                            cmdWrite.ExecuteNonQuery();
                        }
                    }
                    catch (Exception ex4)
                    {
                        System.Console.WriteLine("CreateEmployeeUploadCapsPayFormat::ExecuteNonQuery() => {0} {1}\n", ex4.Message.ToString(), cmdWrite.Parameters["@ssn"].ToString());
                    }
                }
            }
        }



        public void CreateEmployeeUploadCSVFormat()
        {
            //DataTable dtInput = (DataTable)dgvExcelData.DataSource;
            try
            {
                DataTable dtInput = this.InputTable;
                int nCapsPayUserId = GetCapsPayUserId();
                CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
                System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
                if (WriteServer.Trim().Length == 0)
                {
                    WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
                }
                else
                {
                    WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId).Replace("{pwd}", this.WritePassword);
                }

                WriteConnection.Open();

                //System.Console.WriteLine("Employee CSV row count={0}\n", dtInput.Rows.Count);

                if (WriteConnection.State == ConnectionState.Open)
                {
                    System.Data.SqlClient.SqlCommand cmdWrite = new System.Data.SqlClient.SqlCommand();
                    cmdWrite.Connection = WriteConnection;
                    cmdWrite.CommandType = CommandType.Text;
                    //cmdWrite.CommandText = "INSERT INTO vi_CAPSCSVInterface_batch (file_name, description, Client_Name, Proj_Name, create_datetime) VALUES (@file_name, @description, @Client_Name, @Proj_Name, @create_datetime)";
                    cmdWrite.CommandText = "INSERT INTO vi_interface_employee ( " +
                        "idinterface_batch, ssn, first_name, last_name, middle_initial, " +
                        " employee_type, fed_id, corp_name, birth_date, address_1, " +
                        " address_2, city, state, zip, phone, " +
                        " gender, ethnicity, EEO1_class, hire_date, rehire_date, " +
                        " service_date, term_date, union_id, tax_state, eligible_for_rehire, " +
                        " marital_status, num_allowances, idEmployee, idProject_employee, ideor_employee, " +
                        " ideor_loan_out_corp, Deleted, status, msg, update_count, create_datetime, update_datetime, update_user, misc_1_info, misc_2_info, misc_3_info, misc_4_info, department, team_area, wt_gl_pr_code, pay_rate, pay_frequency)" + //, update_datetime, update_user )" +
                        " VALUES ( " +
                        " @id_interface_batch, @ssn, @first_name, @last_name, @middle_initial, " +
                        " @employee_type, @fed_id, @corp_name, @birth_date, @address_1, " +
                        " @address_2, @city, @state, @zip, @phone, " +
                        " @gender, @ethnicity, @EEO1_class, @hire_date, @rehire_date, " +
                        " @service_date, @term_date, @union_id, @tax_state, @eligible_for_rehire, " +
                        " @marital_status, @num_allowances, @idEmployee, @idProject_employee, @ideor_employee, " +
                        " @ideor_loan_out_corp, @Deleted, @status, @msg, @update_count, @create_datetime, @update_datetime, @update_user, @misc_1_info, @misc_2_info, @misc_3_info, @misc_4_info, @department, @team_area, @wt_gl_pr_code, @pay_rate, @pay_frequency)"; // , @update_datetime, @update_user )";

                    if (this.SchemaFormat.Equals("Column_Name_Id"))
                    {
                        cmdWrite.CommandText = "INSERT INTO vi_interface_employee ( " +
                            "interface_batch_id, ssn, first_name, last_name, middle_initial, " +
                            " employee_type, fed_id, corp_name, birth_date, address_1, " +
                            " address_2, city, state, zip, phone, " +
                            " gender, ethnicity, EEO1_class, hire_date, rehire_date, " +
                            " service_date, term_date, union_id, tax_state, eligible_for_rehire, " +
                            " marital_status, num_allowances, Employee_Id, Project_employee_id, eor_employee_id, " +
                            " eor_loan_out_corp_id, Is_Deleted, status, msg, update_count, created_on, updated_datetime, update_user, misc_1_info, misc_2_info, misc_3_info, misc_4_info, department, team_area, wt_gl_pr_code, pay_rate, pay_frequency)" + //, update_datetime, update_user )" +
                            " VALUES ( " +
                            " @id_interface_batch, @ssn, @first_name, @last_name, @middle_initial, " +
                            " @employee_type, @fed_id, @corp_name, @birth_date, @address_1, " +
                            " @address_2, @city, @state, @zip, @phone, " +
                            " @gender, @ethnicity, @EEO1_class, @hire_date, @rehire_date, " +
                            " @service_date, @term_date, @union_id, @tax_state, @eligible_for_rehire, " +
                            " @marital_status, @num_allowances, @idEmployee, @idProject_employee, @ideor_employee, " +
                            " @ideor_loan_out_corp, @Deleted, @status, @msg, @update_count, @create_datetime, @update_datetime, @update_user, @misc_1_info, @misc_2_info, @misc_3_info, @misc_4_info, @department, @team_area, @wt_gl_pr_code, @pay_rate, @pay_frequency)"; // , @update_datetime, @update_user )";

                    }
                    cmdWrite.Parameters.Add("@id_interface_batch", System.Data.SqlDbType.BigInt);
                    cmdWrite.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar, 11);
                    cmdWrite.Parameters.Add("@first_name", System.Data.SqlDbType.VarChar, 20);
                    cmdWrite.Parameters.Add("@last_name", System.Data.SqlDbType.VarChar, 20);
                    cmdWrite.Parameters.Add("@middle_initial", System.Data.SqlDbType.VarChar, 2);
                    cmdWrite.Parameters.Add("@employee_type", System.Data.SqlDbType.VarChar, 2);
                    cmdWrite.Parameters.Add("@fed_id", System.Data.SqlDbType.VarChar, 11);
                    cmdWrite.Parameters.Add("@corp_name", System.Data.SqlDbType.VarChar, 11);
                    cmdWrite.Parameters.Add("@birth_date", System.Data.SqlDbType.Date);
                    cmdWrite.Parameters.Add("@address_1", System.Data.SqlDbType.VarChar, 40);
                    cmdWrite.Parameters.Add("@address_2", System.Data.SqlDbType.VarChar, 40);
                    cmdWrite.Parameters.Add("@city", System.Data.SqlDbType.VarChar, 30);
                    cmdWrite.Parameters.Add("@state", System.Data.SqlDbType.VarChar, 2);
                    cmdWrite.Parameters.Add("@zip", System.Data.SqlDbType.VarChar, 10);
                    cmdWrite.Parameters.Add("@phone", System.Data.SqlDbType.VarChar, 20);
                    cmdWrite.Parameters.Add("@gender", System.Data.SqlDbType.VarChar, 1);
                    cmdWrite.Parameters.Add("@ethnicity", System.Data.SqlDbType.VarChar, 1);
                    cmdWrite.Parameters.Add("@EEO1_class", System.Data.SqlDbType.VarChar, 3);
                    cmdWrite.Parameters.Add("@hire_date", System.Data.SqlDbType.Date);
                    cmdWrite.Parameters.Add("@rehire_date", System.Data.SqlDbType.Date);
                    cmdWrite.Parameters.Add("@service_date", System.Data.SqlDbType.Date);
                    cmdWrite.Parameters.Add("@term_date", System.Data.SqlDbType.Date);
                    cmdWrite.Parameters.Add("@union_id", System.Data.SqlDbType.VarChar, 10);
                    cmdWrite.Parameters.Add("@tax_state", System.Data.SqlDbType.VarChar, 2);
                    cmdWrite.Parameters.Add("@eligible_for_rehire", System.Data.SqlDbType.VarChar, 1);
                    cmdWrite.Parameters.Add("@marital_status", System.Data.SqlDbType.VarChar, 2);
                    cmdWrite.Parameters.Add("@num_allowances", System.Data.SqlDbType.SmallInt);
                    cmdWrite.Parameters.Add("@idEmployee", System.Data.SqlDbType.BigInt);
                    cmdWrite.Parameters.Add("@idProject_employee", System.Data.SqlDbType.BigInt);
                    cmdWrite.Parameters.Add("@ideor_employee", System.Data.SqlDbType.BigInt);
                    cmdWrite.Parameters.Add("@ideor_loan_out_corp", System.Data.SqlDbType.BigInt);
                    cmdWrite.Parameters.Add("@Deleted", System.Data.SqlDbType.SmallInt);
                    cmdWrite.Parameters.Add("@status", System.Data.SqlDbType.VarChar, 14);
                    cmdWrite.Parameters.Add("@msg", System.Data.SqlDbType.VarChar, 255);
                    cmdWrite.Parameters.Add("@update_count", System.Data.SqlDbType.Int);
                    cmdWrite.Parameters.Add("@create_datetime", System.Data.SqlDbType.DateTime);
                    cmdWrite.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime);
                    cmdWrite.Parameters.Add("@update_user", System.Data.SqlDbType.Int);
                    cmdWrite.Parameters.Add("@misc_1_info", System.Data.SqlDbType.VarChar, 40);
                    cmdWrite.Parameters.Add("@misc_2_info", System.Data.SqlDbType.VarChar, 40);
                    cmdWrite.Parameters.Add("@misc_3_info", System.Data.SqlDbType.VarChar, 40);
                    cmdWrite.Parameters.Add("@misc_4_info", System.Data.SqlDbType.VarChar, 40);
                    cmdWrite.Parameters.Add("@department", System.Data.SqlDbType.VarChar, 40);
                    cmdWrite.Parameters.Add("@team_area", System.Data.SqlDbType.VarChar, 40);
                    cmdWrite.Parameters.Add("@wt_gl_pr_code", System.Data.SqlDbType.VarChar, 40);
                    cmdWrite.Parameters.Add("@pay_rate", System.Data.SqlDbType.Decimal, 16);
                    cmdWrite.Parameters["@pay_rate"].Precision = 16;
                    cmdWrite.Parameters["@pay_rate"].Scale = 4;
                    cmdWrite.Parameters.Add("@pay_frequency", System.Data.SqlDbType.VarChar, 2);

                    //cmdWrite.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime);
                    //cmdWrite.Parameters.Add("@update_user", System.Data.SqlDbType.BigInt);
                    //cmdWrite.Parameters.Add("@file_name", System.Data.SqlDbType.VarChar).Value = tbxExcelSpreadsheetToImport.Text;
                    //cmdWrite.Parameters.Add("@description", System.Data.SqlDbType.VarChar).Value = strDescription;
                    //cmdWrite.Parameters.Add("@Client_Name", System.Data.SqlDbType.VarChar).Value = tbxCustNo.Text;
                    //cmdWrite.Parameters.Add("@Proj_Name", System.Data.SqlDbType.VarChar).Value = tbxJobNo.Text;
                    //string strNow = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                    //cmdWrite.Parameters.Add("@create_datetime", System.Data.SqlDbType.DateTime).Value = strNow;
                    cmdWrite.Prepare();
                    for (int i = 0; i < dtInput.Rows.Count; i++)
                    {
                        // "SSN","First Name","Last Name","Middle Initial","Address 1","Address 2","City","State","Zip Code","Telephone 1","Gender","Race / Ethnicity","EEO-1 Category","Birthdate","Hire Date","Re-Hire Date","Service Date","Date Terminated","Misc 4 Info","Misc 1 Info","Misc 2 Info","Misc 3 Info","Union Code","State","State","Eligible for Rehire","I9 Exp Date","Term Reason Code","Status","Pay Rate","Workers Comp Code","Department","Team / Area","Work Type"

                        cmdWrite.Parameters["@id_interface_batch"].Value = BatchId;
                        cmdWrite.Parameters["@ssn"].Value = dtInput.Rows[i]["SSN"].ToString().Replace("-", "").Trim();
                        cmdWrite.Parameters["@last_name"].Value = dtInput.Rows[i]["Last Name"].ToString().Trim();
                        cmdWrite.Parameters["@first_name"].Value = dtInput.Rows[i]["First Name"].ToString().Trim();
                        cmdWrite.Parameters["@middle_initial"].Value = dtInput.Rows[i]["Middle Initial"].ToString().Trim();
                        if (dtInput.Columns.Contains("Misc 2 Info"))
                            cmdWrite.Parameters["@employee_type"].Value = dtInput.Rows[i]["Misc 2 Info"].ToString().Trim();
                        else 
                            cmdWrite.Parameters["@employee_type"].Value = "";
                        cmdWrite.Parameters["@fed_id"].Value = DBNull.Value; // dtInput.Rows[i]["cfedid"].ToString();
                        cmdWrite.Parameters["@corp_name"].Value = DBNull.Value; // dtInput.Rows[i]["corp_name"].ToString();
                        cmdWrite.Parameters["@birth_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["Birthdate"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        cmdWrite.Parameters["@address_1"].Value = dtInput.Rows[i]["Address 1"].ToString().Trim();
                        cmdWrite.Parameters["@address_2"].Value = dtInput.Rows[i]["Address 2"].ToString().Trim();
                        cmdWrite.Parameters["@city"].Value = dtInput.Rows[i]["City"].ToString().Trim();
                        cmdWrite.Parameters["@state"].Value = dtInput.Rows[i]["State"].ToString().Trim();
                        cmdWrite.Parameters["@zip"].Value = dtInput.Rows[i]["Zip Code"].ToString().Trim().Substring(0, 5);
                        cmdWrite.Parameters["@phone"].Value = dtInput.Rows[i]["Telephone 1"].ToString().Trim().Replace("-", "").Replace("(", "").Replace(")", "").Replace(".", "").Replace(" ", "").Replace("[", "").Replace("]", "");
                        cmdWrite.Parameters["@gender"].Value = dtInput.Rows[i]["Gender"].ToString().Trim();
                        if (dtInput.Columns.Contains("Race / Ethnicity"))
                            cmdWrite.Parameters["@ethnicity"].Value = dtInput.Rows[i]["Race / Ethnicity"].ToString().Trim();
                        else
                            cmdWrite.Parameters["@ethnicity"].Value = "";
                        if (dtInput.Columns.Contains("EEO-1 Category"))
                            cmdWrite.Parameters["@EEO1_class"].Value = dtInput.Rows[i]["EEO-1 Category"].ToString().Trim();
                        else
                            cmdWrite.Parameters["@EEO1_class"].Value = "";
                        try
                        {
                            cmdWrite.Parameters["@hire_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["Hire Date"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@hire_date"].Value = System.DateTime.Now.ToString("yyyy-MM-dd 00:00:00");
                            System.Console.WriteLine("Hire Date format");
                        }
                        try
                        {
                            cmdWrite.Parameters["@rehire_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["Re-Hire Date"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@rehire_date"].Value = DBNull.Value;
                            System.Console.WriteLine("Rehire Date format");
                        }
                        try
                        {
                            cmdWrite.Parameters["@service_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["Service Date"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@service_date"].Value = DBNull.Value;
                            System.Console.WriteLine("Service Date format");
                        }
                        // "","","","","","","","","","","","","","","","","","","Misc 4 Info","Misc 1 Info","","Misc 3 Info","","","","","I9 Exp Date","Term Reason Code","","Pay Rate","Workers Comp Code","Department","Team / Area","Work Type"
                        try
                        {
                            cmdWrite.Parameters["@term_date"].Value = Convert.ToDateTime(dtInput.Rows[i]["Date Terminated"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@term_date"].Value = DBNull.Value;
                            System.Console.WriteLine("Term Date format");
                        }
                        if (dtInput.Rows[i]["Union Code"].ToString().Trim().Length == 0)
                            cmdWrite.Parameters["@union_id"].Value = "NON";
                        else 
                            cmdWrite.Parameters["@union_id"].Value = dtInput.Rows[i]["Union Code"].ToString().Trim();
                        if (dtInput.Columns.Contains("Tax State"))
                            cmdWrite.Parameters["@tax_state"].Value = dtInput.Rows[i]["Tax State"].ToString().Trim();
                        else if (dtInput.Columns.Contains("State1"))
                            cmdWrite.Parameters["@tax_state"].Value = dtInput.Rows[i]["State1"].ToString().Trim();
                        else if (dtInput.Columns.Contains("State2"))
                            cmdWrite.Parameters["@tax_state"].Value = dtInput.Rows[i]["State2"].ToString().Trim();
                        else if (dtInput.Columns.Contains("State 1"))
                            cmdWrite.Parameters["@tax_state"].Value = dtInput.Rows[i]["State 1"].ToString().Trim();
                        else if (dtInput.Columns.Contains("State 2"))
                            cmdWrite.Parameters["@tax_state"].Value = dtInput.Rows[i]["State 2"].ToString().Trim();
                        else
                            cmdWrite.Parameters["@tax_state"].Value = "";
                        if (dtInput.Columns.Contains("Eligible for Rehire"))
                            cmdWrite.Parameters["@eligible_for_rehire"].Value = dtInput.Rows[i]["Eligible for Rehire"].ToString().Trim();
                        else 
                            cmdWrite.Parameters["@eligible_for_rehire"].Value = DBNull.Value;
                        cmdWrite.Parameters["@marital_status"].Value = "S"; // dtInput.Rows[i]["cmarry"];
                        cmdWrite.Parameters["@num_allowances"].Value = "1"; // dtInput.Rows[i]["nfallow"];
                        cmdWrite.Parameters["@idEmployee"].Value = DBNull.Value; // reader[""];
                        cmdWrite.Parameters["@idProject_employee"].Value = DBNull.Value; // reader[""];
                        cmdWrite.Parameters["@ideor_employee"].Value = DBNull.Value; // reader[""];
                        cmdWrite.Parameters["@ideor_loan_out_corp"].Value = DBNull.Value; // reader[""];
                        cmdWrite.Parameters["@Deleted"].Value = 0;
                        cmdWrite.Parameters["@status"].Value = DBNull.Value;
                        cmdWrite.Parameters["@msg"].Value = DBNull.Value;
                        cmdWrite.Parameters["@update_count"].Value = 0;
                        cmdWrite.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                        cmdWrite.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                        cmdWrite.Parameters["@update_user"].Value = nCapsPayUserId;

                        if (dtInput.Columns.Contains("Misc 1 Info"))
                            cmdWrite.Parameters["@misc_1_info"].Value = dtInput.Rows[i]["Misc 1 Info"].ToString();
                        else
                            cmdWrite.Parameters["@misc_1_info"].Value = DBNull.Value;

                        if (dtInput.Columns.Contains("Misc 2 Info"))
                            cmdWrite.Parameters["@misc_2_info"].Value = dtInput.Rows[i]["Misc 2 Info"].ToString();
                        else
                            cmdWrite.Parameters["@misc_2_info"].Value = DBNull.Value;

                        if (dtInput.Columns.Contains("Misc 3 Info"))
                            cmdWrite.Parameters["@misc_3_info"].Value = dtInput.Rows[i]["Misc 3 Info"].ToString();
                        else 
                            cmdWrite.Parameters["@misc_3_info"].Value = DBNull.Value;

                        if (dtInput.Columns.Contains("Misc 4 Info"))
                            cmdWrite.Parameters["@misc_4_info"].Value = dtInput.Rows[i]["Misc 4 Info"].ToString();
                        else 
                            cmdWrite.Parameters["@misc_4_info"].Value = DBNull.Value;

                        if (dtInput.Columns.Contains("Department"))
                            cmdWrite.Parameters["@department"].Value = dtInput.Rows[i]["Department"].ToString();
                        else
                            cmdWrite.Parameters["@department"].Value = DBNull.Value;

                        if (dtInput.Columns.Contains("Team / Area"))
                            cmdWrite.Parameters["@team_area"].Value =  dtInput.Rows[i]["Team / Area"].ToString();
                        else
                            cmdWrite.Parameters["@team_area"].Value = DBNull.Value;

                        if (dtInput.Columns.Contains("WT GL/PR Code"))
                            cmdWrite.Parameters["@wt_gl_pr_code"].Value = dtInput.Rows[i]["WT GL/PR Code"].ToString();
                        else 
                            cmdWrite.Parameters["@wt_gl_pr_code"].Value = DBNull.Value;

                        if (dtInput.Columns.Contains("Pay Rate"))
                        {
                            if (dtInput.Rows[i]["Pay Rate"].ToString().Trim().Length > 0)
                                cmdWrite.Parameters["@pay_rate"].Value = dtInput.Rows[i]["Pay Rate"].ToString();
                            else
                                cmdWrite.Parameters["@pay_rate"].Value = DBNull.Value;
                        }
                        else
                            cmdWrite.Parameters["@pay_rate"].Value = DBNull.Value;

                        if (dtInput.Columns.Contains("pay_frequency"))
                            cmdWrite.Parameters["@pay_frequency"].Value = dtInput.Rows[i]["pay_frequency"].ToString();
                        else if (dtInput.Columns.Contains("Misc 3 Info"))
                        {
                            String strFrequency = dtInput.Rows[i]["Misc 3 Info"].ToString().Trim();
                            if (!strFrequency.Equals("BW"))
                            {
                                strFrequency = (strFrequency + "  ").Substring(0, 1);
                            }
                            cmdWrite.Parameters["@pay_frequency"].Value = strFrequency;
                        }
                        else
                            cmdWrite.Parameters["@pay_frequency"].Value = DBNull.Value;


                        //cmdWrite.Parameters["@update_datetime"].Value = null;
                        //cmdWrite.Parameters["@update_user"].Value = null;
                        // System.Console.WriteLine("{0}:{1}\n", dtInput.Rows[i]["Last Name"], dtInput.Rows[i]["SSN"]);
                        //System.Console.WriteLine("{0}\n", cmdWrite.CommandText.ToString());
                        cmdWrite.Prepare();
                        cmdWrite.ExecuteNonQuery();
                    }
                }
            }
            catch (Exception exEECSV)
            {
                System.Console.WriteLine("Exception caught in CreateEmployeeUploadCSVFormat():\n");
                System.Console.WriteLine(exEECSV.Message);
                System.Console.WriteLine(exEECSV.Source);
                System.Console.WriteLine(exEECSV.StackTrace);
            }
        }


        public string GetCapsPayOccupationDescription(String strOccCode, int idContract, out String strOccupationCode, out String strWCCode, out String strUnionId)
        {
            String strCapsPayOccupationCode = String.Empty;
            String strCapsPayWCCode = String.Empty;
            strOccupationCode = String.Empty;
            strWCCode = String.Empty;
            strUnionId = String.Empty;

            // string strSQL = "SELECT idScheduleOccupation, idSchedule, occ_code, am_occ_code, wcomp_type_code FROM hg_schedule_occupation WHERE description = '@FullOccupationDescription' AND is_active=1 AND Deleted = 0;";
            // string strSQL = "rp_get_occ_code_from_description1 ";

            string strSQL = "SELECT * FROM vwIF_GetOccupationList WHERE occ_code = '@pOccupationDescription' AND idContract = @pIdContract ";
            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "SELECT * FROM CapsPay.vwIF_GetOccupationList WHERE occ_code = '@pOccupationDescription' AND Contract_Id = @pIdContract ";
            }
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if (this.ReadServer.Trim().Length == 0)
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
            if (ReadConnection.State == ConnectionState.Open)
            {
                // System.Console.ReadLine("connection open\n");
                System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = ReadConnection;

                cmd.Parameters.Add("@pOccupationDescription", System.Data.SqlDbType.VarChar, 255).Value = strOccCode;
                cmd.Parameters.Add("@pIdContract", System.Data.SqlDbType.BigInt).Value = idContract;
                // cmd.Parameters.Add("@pContractName", System.Data.SqlDbType.VarChar).Value = "NON";

                strSQL = strSQL.Replace("@pOccupationDescription", strOccCode);
                strSQL = strSQL.Replace("@pIdContract", idContract.ToString());
                // strSQL = strSQL.Replace("@FullOccupationDescription", strFullJobDescription);

                cmd.CommandText = strSQL;
                cmd.CommandType = CommandType.Text;
                // cmd.CommandType = CommandType.StoredProcedure;
                cmd.Prepare();
                for (int i = 0; i < cmd.Parameters.Count; i++)
                {
                    //System.Console.WriteLine("parameter#{0}, name:{1}", i, cmd.Parameters[i].ParameterName.ToString());
                }
                //  cmd.Parameters.Add("@FullDescription", System.Data.SqlDbType.VarChar).Value = strFullJobDescription;
                //System.Console.WriteLine("EXEC: {0}\n", cmd.CommandText);
                System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                if (reader.HasRows)
                {
                    while (reader.Read())
                    {
                        strCapsPayOccupationCode = reader["occ_code"].ToString().Trim();
                        strOccupationCode = reader["occ_code"].ToString().Trim();
                        strWCCode = reader["wcomp_type_code"].ToString().Trim();
                        strUnionId = reader["union_id"].ToString().Trim();
                        break;
                    }

                }
                reader.Close();
                ReadConnection.Close();
            }
            if ((strOccupationCode == null) || (strOccupationCode.ToString().Trim().Length == 0))
            {
                strSQL = "SELECT * FROM vwIF_GetOccupationList WHERE occ_code LIKE '@pOccupationDescription%' AND idContract = @pIdContract ";
                if (SchemaFormat.Equals("Column_Name_Id"))
                {
                    strSQL = "SELECT * FROM CapsPay.vwIF_GetOccupationList WHERE occ_code LIKE '@pOccupationDescription%' AND Contract_Id = @pIdContract ";
                }
                if (this.ReadServer.Trim().Length == 0)
                {
                    ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
                }
                else
                {
                    ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
                }

                ReadConnection.Open();
                if (ReadConnection.State == ConnectionState.Open)
                {
                    // System.Console.ReadLine("connection open\n");
                    System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                    cmd.Connection = ReadConnection;

                    cmd.Parameters.Add("@pOccupationDescription", System.Data.SqlDbType.VarChar, 255).Value = strOccCode;
                    cmd.Parameters.Add("@pIdContract", System.Data.SqlDbType.BigInt).Value = idContract;
                    // cmd.Parameters.Add("@pContractName", System.Data.SqlDbType.VarChar).Value = "NON";

                    strSQL = strSQL.Replace("@pOccupationDescription", strOccCode);
                    strSQL = strSQL.Replace("@pIdContract", idContract.ToString());
                    // strSQL = strSQL.Replace("@FullOccupationDescription", strFullJobDescription);

                    cmd.CommandText = strSQL;
                    cmd.CommandType = CommandType.Text;
                    // cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Prepare();
                    for (int i = 0; i < cmd.Parameters.Count; i++)
                    {
                        //System.Console.WriteLine("parameter#{0}, name:{1}", i, cmd.Parameters[i].ParameterName.ToString());
                    }
                    //  cmd.Parameters.Add("@FullDescription", System.Data.SqlDbType.VarChar).Value = strFullJobDescription;
                    //System.Console.WriteLine("EXEC: {0}\n", cmd.CommandText);
                    System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                    if (reader.HasRows)
                    {
                        while (reader.Read())
                        {
                            strCapsPayOccupationCode = reader["occ_code"].ToString().Trim();
                            strOccupationCode = reader["occ_code"].ToString().Trim();
                            strWCCode = reader["wcomp_type_code"].ToString().Trim();
                            strUnionId = reader["union_id"].ToString().Trim();
                            break;
                        }

                    }
                    reader.Close();
                    ReadConnection.Close();
                }
            }

            return (strCapsPayOccupationCode);
        }


        public string GetCapsPayOccupationCode(String strFullJobDescription, int idContract, out String strOccupationCode, out String strWCCode, ref String strUnionId)
        {
            String strCapsPayOccupationCode = String.Empty;
            String strCapsPayWCCode = String.Empty;
            strOccupationCode = String.Empty;
            strWCCode = String.Empty;
            if (strUnionId == String.Empty)
            {
                strUnionId = "NON";
            }
//            strUnionId = String.Empty;

            // string strSQL = "SELECT idScheduleOccupation, idSchedule, occ_code, am_occ_code, wcomp_type_code FROM hg_schedule_occupation WHERE description = '@FullOccupationDescription' AND is_active=1 AND Deleted = 0;";
            // string strSQL = "rp_get_occ_code_from_description1 ";
            string strSQL = "SELECT * FROM vwIF_GetOccupationList WHERE description = '@pOccupationDescription' AND idContract = @pIdContract AND union_id = '@pUnionCode' ";
            if (SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "SELECT * FROM CapsPay.vwIF_GetOccupationList WHERE description = '@pOccupationDescription' AND Contract_Id = @pIdContract AND union_id = '@pUnionCode' ";
            }


            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if (this.ReadServer.Trim().Length == 0)
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
            if (ReadConnection.State == ConnectionState.Open)
            {
                // System.Console.ReadLine("connection open\n");
               System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = ReadConnection;

                cmd.Parameters.Add("@pOccupationDescription", System.Data.SqlDbType.VarChar, 255).Value = strFullJobDescription;
                cmd.Parameters.Add("@pIdContract", System.Data.SqlDbType.BigInt).Value = idContract;
                // cmd.Parameters.Add("@pContractName", System.Data.SqlDbType.VarChar).Value = "NON";

                strSQL = strSQL.Replace("@pOccupationDescription", strFullJobDescription);
                strSQL = strSQL.Replace("@pIdContract", idContract.ToString());
                strSQL = strSQL.Replace("@pUnionCode",  strUnionId.ToString());

                // strSQL = strSQL.Replace("@FullOccupationDescription", strFullJobDescription);

                cmd.CommandText = strSQL;
                cmd.CommandType = CommandType.Text;
                // cmd.CommandType = CommandType.StoredProcedure;
                cmd.Prepare();
                /*
                for (int i = 0; i < cmd.Parameters.Count; i++)
                {
                    System.Console.WriteLine("parameter#{0}, name:{1}", i, cmd.Parameters[i].ParameterName.ToString());
                }
                 */
                //  cmd.Parameters.Add("@FullDescription", System.Data.SqlDbType.VarChar).Value = strFullJobDescription;
                //System.Console.WriteLine("EXEC: {0}\n", cmd.CommandText);
                System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                if (reader.HasRows)
                {
                    while (reader.Read())
                    {
                        strCapsPayOccupationCode = reader["occ_code"].ToString().Trim();
                        strOccupationCode = reader["occ_code"].ToString().Trim();
                        strWCCode = reader["wcomp_type_code"].ToString().Trim();
                        strUnionId = reader["union_id"].ToString().Trim();
                        break;
                    }

                }
                reader.Close();
                ReadConnection.Close();
            }
            if ((strOccupationCode == null) || strCapsPayOccupationCode.ToString().Trim().Length == 0)
            {
                strSQL = "SELECT * FROM vwIF_GetOccupationList WHERE description LIKE '@pOccupationDescription%' AND idContract = @pIdContract AND union_id = '@pUnionCode' ";
                if (SchemaFormat.Equals("Column_Name_Id"))
                {
                    strSQL = "SELECT * FROM CapsPay.vwIF_GetOccupationList WHERE description LIKE '@pOccupationDescription%' AND Contract_Id = @pIdContract AND union_id = '@pUnionCode' ";
                }
                ReadConnection = new System.Data.SqlClient.SqlConnection();
                if (this.ReadServer.Trim().Length == 0)
                {
                    ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
                }
                else
                {
                    ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
                }

                ReadConnection.Open();
                if (ReadConnection.State == ConnectionState.Open)
                {
                    // System.Console.ReadLine("connection open\n");
                    System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                    cmd.Connection = ReadConnection;

                    cmd.Parameters.Add("@pOccupationDescription", System.Data.SqlDbType.VarChar, 255).Value = strFullJobDescription;
                    cmd.Parameters.Add("@pIdContract", System.Data.SqlDbType.BigInt).Value = idContract;
                    // cmd.Parameters.Add("@pContractName", System.Data.SqlDbType.VarChar).Value = "NON";

                    strSQL = strSQL.Replace("@pOccupationDescription", strFullJobDescription);
                    strSQL = strSQL.Replace("@pIdContract", idContract.ToString());
                    strSQL = strSQL.Replace("@pUnionCode", strUnionId.ToString());

                    // strSQL = strSQL.Replace("@FullOccupationDescription", strFullJobDescription);

                    cmd.CommandText = strSQL;
                    cmd.CommandType = CommandType.Text;
                    // cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Prepare();
                    /*
                    for (int i = 0; i < cmd.Parameters.Count; i++)
                    {
                        System.Console.WriteLine("parameter#{0}, name:{1}", i, cmd.Parameters[i].ParameterName.ToString());
                    }
                     */
                    //  cmd.Parameters.Add("@FullDescription", System.Data.SqlDbType.VarChar).Value = strFullJobDescription;
                    //System.Console.WriteLine("EXEC: {0}\n", cmd.CommandText);
                    System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                    if (reader.HasRows)
                    {
                        while (reader.Read())
                        {
                            strCapsPayOccupationCode = reader["occ_code"].ToString().Trim();
                            strOccupationCode = reader["occ_code"].ToString().Trim();
                            strWCCode = reader["wcomp_type_code"].ToString().Trim();
                            strUnionId = reader["union_id"].ToString().Trim();
                            break;
                        }

                    }
                    reader.Close();
                    ReadConnection.Close();
                }
            }
            return (strCapsPayOccupationCode);
        }


        public string GetCapsPayOccupationCodeMapped(String strOccCodeIn, int idContract, out String strOccupationCode, out String strWCCode, out String strUnionId)
        {
            String strCapsPayOccupationCode = String.Empty;
            String strCapsPayWCCode = String.Empty;
            strOccupationCode = String.Empty;
            strWCCode = String.Empty;
            strUnionId = String.Empty;

            // string strSQL = "SELECT idScheduleOccupation, idSchedule, occ_code, am_occ_code, wcomp_type_code FROM hg_schedule_occupation WHERE description = '@FullOccupationDescription' AND is_active=1 AND Deleted = 0;";
            // string strSQL = "rp_get_occ_code_from_description1 ";
            string strSQL = "SELECT * FROM vwIF_GetOccupationList WHERE idContract = @pIdContract AND (occ_code_in = '@pOccCodeIn' OR occ_code = '@pOccCodeIn') ";
            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "SELECT * FROM CapsPay.vwIF_GetOccupationList WHERE Contract_Id = @pIdContract AND (occ_code_in = '@pOccCodeIn' OR occ_code = '@pOccCodeIn') ";
            }

            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if (this.ReadServer.Trim().Length == 0)
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
            if (ReadConnection.State == ConnectionState.Open)
            {
                // System.Console.ReadLine("connection open\n");
               System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = ReadConnection;

                cmd.Parameters.Add("@pOccCodeIn", System.Data.SqlDbType.VarChar).Value = strOccCodeIn;
                cmd.Parameters.Add("@pIdContract", System.Data.SqlDbType.BigInt).Value = idContract;
                // cmd.Parameters.Add("@pContractName", System.Data.SqlDbType.VarChar).Value = "NON";

                strSQL = strSQL.Replace("@pOccCodeIn", strOccCodeIn);
                strSQL = strSQL.Replace("@pidContract", idContract.ToString());
                // strSQL = strSQL.Replace("@FullOccupationDescription", strFullJobDescription);

                cmd.CommandText = strSQL;
                cmd.CommandType = CommandType.Text;
                // cmd.CommandType = CommandType.StoredProcedure;
                cmd.Prepare();
                /*
                for (int i = 0; i < cmd.Parameters.Count; i++)
                {
                    System.Console.WriteLine("parameter#{0}, name:{1}", i, cmd.Parameters[i].ParameterName.ToString());
                }
                 */
                //  cmd.Parameters.Add("@FullDescription", System.Data.SqlDbType.VarChar).Value = strFullJobDescription;
                //System.Console.WriteLine("EXEC: {0}\n", cmd.CommandText);
                System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                if (reader.HasRows)
                {
                    while (reader.Read())
                    {
                        strCapsPayOccupationCode = reader["occ_code"].ToString().Trim();
                        strOccupationCode = reader["occ_code"].ToString().Trim();
                        strWCCode = reader["wcomp_type_code"].ToString().Trim();
                        strUnionId = reader["union_id"].ToString().Trim();
                        break;
                    }

                }
                reader.Close();
                ReadConnection.Close();
            }
            return (strCapsPayOccupationCode);
        }



        public string GetWCClassCode(String strWorkState, String strCapsPayWCCode)
        {
            String strWCClassCode = string.Empty;
            string strSQL = "SELECT work_comp_type, am_wcomp_code AS wc_class_code , state AS work_state " +
                            "    FROM ax_work_comp_mapping " +
                            "    JOIN ax_work_comp_def ON ax_work_comp_def.idax_work_comp_def = ax_work_comp_mapping.idax_work_comp_def " +
                            "    WHERE ax_work_comp_mapping.Deleted = 0 " +
                            "    AND ax_work_comp_def.Deleted = 0 " +
                            "    AND work_comp_type = '@work_comp_type' AND state = '@work_state' ";

            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
            if (ReadConnection.State == ConnectionState.Open)
            {
                // System.Console.WriteLine("connection open\n");
               System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = ReadConnection;
                strSQL = strSQL.Replace("@work_comp_type", strCapsPayWCCode);
                strSQL = strSQL.Replace("@work_state", strWorkState);
                // System.Console.WriteLine("workcomp class:  {0}\n", strSQL);
                cmd.CommandText = strSQL;
                cmd.CommandType = CommandType.Text;
                //  cmd.Parameters.Add("@FullDescription", System.Data.SqlDbType.VarChar).Value = strFullJobDescription;
                // System.Console.WriteLine("EXEC: {0}\n", cmd.CommandText);
                System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                if (reader.HasRows)
                {
                    while (reader.Read())
                    {
                        strWCClassCode = reader["wc_class_code"].ToString().Trim();
                        break;
                    }

                }
                reader.Close();
                ReadConnection.Close();
            }
            return (strWCClassCode);
        }


        public String GetWeekStartDate(String strWorkDate, String strStartOfWorkWeek)
        {
            String strWeekStartDate = String.Empty;

            return (strWeekStartDate);
        }

        public DataTable GetEmployeePayScaleRates()
        {
            DataTable dtOutput = new DataTable();

            string strSQL = "SELECT sr.ssn, p.idProject, p.Proj_Name, sr.hourly_rate " +
                " FROM vi_incoming_interface_alternate_scale_rates sr  " +
                " JOIN cl_project p ON sr.idProject = p.idProject " +
	            " AND p.Deleted = 0 ";
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
            if (ReadConnection.State == ConnectionState.Open)
            {
                // System.Console.WriteLine("connection open\n");
               System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = ReadConnection;
                cmd.CommandText = strSQL;
                System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                if (reader.HasRows)
                {
                    dtOutput.Load(reader);
                }
                reader.Close();
                ReadConnection.Close();
            }
            return (dtOutput);
        }

        public int GetCapsPayUserId()
        {
            int nCapsPayUserId = 0;
            string strSQL = "SELECT idSecurity_user FROM sys_security_user WHERE user_id = @UserId;";
            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "SELECT Security_User_Id FROM CapsPay.sys_security_user WHERE user_id = @UserId;";
            }

            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
            if (ReadConnection.State == ConnectionState.Open)
            {
                // System.Console.WriteLine("connection open\n");
               System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = ReadConnection;
                cmd.CommandText = strSQL;
                cmd.Parameters.Add("@UserId", System.Data.SqlDbType.VarChar).Value = Environment.UserName;
                System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                if (reader.HasRows)
                {
                    while (reader.Read())
                    {
                        if (this.SchemaFormat.Equals("Column_Name_Id"))
                        {
                            nCapsPayUserId = Convert.ToInt32(reader["Security_User_Id"].ToString());
                        }
                        else
                        {
                            nCapsPayUserId = Convert.ToInt32(reader["idSecurity_user"].ToString());
                        }
                    }

                }
                reader.Close();
                ReadConnection.Close();
            }
            return (nCapsPayUserId);
        }




        public string CreateCapsPayBatchHeaderRecord(string strDescription)
        {
            CreateCapsPayBatchHeaderRecord();
            return strDescription;
        }


        public string CreateCapsPayBatchHeaderRecord()
        {
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.WriteServer == null) || (this.WriteServer.Trim().Length == 0))
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
            }
            else
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
            }
            WriteConnection.Open();
            if (WriteConnection.State == ConnectionState.Open)
            {
                // string strDescription = "";
                // System.Console.WriteLine("connection open\n");
               System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = WriteConnection;
                cmd.CommandType = CommandType.Text;
                cmd.CommandText = "INSERT INTO vi_interface_batch (file_name, description, id_client, Client_Name, id_project, Proj_Name, create_datetime, update_datetime, update_user) VALUES (@file_name, @description, @idClient, @Client_Name, @idProject, @Proj_Name, @create_datetime, @update_datetime, @update_user); SELECT BatchId = SCOPE_IDENTITY();";
                if (this.SchemaFormat.Equals("Column_Name_Id"))
                {
                    cmd.CommandText = "INSERT INTO CapsPay.vi_interface_batch (File_Name, Description, Client_Id, Project_Id, Created_On, Updated_On, Updated_By) VALUES (@file_name, @description, @idClient, @idProject, @create_datetime, @update_datetime, @update_user); SELECT BatchId = SCOPE_IDENTITY();";
                }
                //cmd.Parameters.Add("@file_name", System.Data.SqlDbType.VarChar).Value = IsTimecardImport.Equals(true) ? TimecardImportFileName : EmployeeImportFileName;
                if ((InputTable.Columns.Contains("FileName")) && (InputTable.Rows.Count > 0))
                    cmd.Parameters.Add("@file_name", System.Data.SqlDbType.VarChar, 255).Value = InputTable.Rows[0]["FileName"].ToString();
                else 
                    cmd.Parameters.Add("@file_name", System.Data.SqlDbType.VarChar, 255).Value = FileName;

                if ((InputTable.Columns.Contains("Description")) && (InputTable.Rows.Count > 0))
                    cmd.Parameters.Add("@description", System.Data.SqlDbType.VarChar, 255).Value = InputTable.Rows[0]["Description"].ToString();
                else 
                    cmd.Parameters.Add("@description", System.Data.SqlDbType.VarChar, 255).Value = Description;

                if ((InputTable.Columns.Contains("idClient")) && (InputTable.Rows.Count > 0))
                    cmd.Parameters.Add("@idClient", System.Data.SqlDbType.Int).Value = InputTable.Rows[0]["idClient"].ToString();
                else 
                    cmd.Parameters.Add("@idClient", System.Data.SqlDbType.Int).Value = ClientId;

                if (this.SchemaFormat.Equals("Column_Name_Id"))
                {
                    if ((InputTable.Columns.Contains("Client_Name")) && (InputTable.Rows.Count > 0))
                        cmd.Parameters.Add("@Client_Name", System.Data.SqlDbType.VarChar, 40).Value = InputTable.Rows[0]["Client_Name"].ToString();
                    else
                        cmd.Parameters.Add("@Client_Name", System.Data.SqlDbType.VarChar, 40).Value = ClientName;
                }
                else
                {
                    if ((InputTable.Columns.Contains("Client_Name")) && (InputTable.Rows.Count > 0))
                        cmd.Parameters.Add("@Client_Name", System.Data.SqlDbType.VarChar, 40).Value = InputTable.Rows[0]["Client_Name"].ToString();
                    else
                        cmd.Parameters.Add("@Client_Name", System.Data.SqlDbType.VarChar, 40).Value = ClientName;
                }

                if (this.SchemaFormat.Equals("Column_Name_Id"))
                {
                    if ((InputTable.Columns.Contains("Proj_Name")) && (InputTable.Rows.Count > 0))
                        cmd.Parameters.Add("@Proj_Name", System.Data.SqlDbType.VarChar, 50).Value = InputTable.Rows[0]["Proj_Name"].ToString();
                    else
                        cmd.Parameters.Add("@Proj_Name", System.Data.SqlDbType.VarChar, 50).Value = ProjectName;
                }
                else
                {
                    if ((InputTable.Columns.Contains("Proj_Name")) && (InputTable.Rows.Count > 0))
                        cmd.Parameters.Add("@Proj_Name", System.Data.SqlDbType.VarChar, 50).Value = InputTable.Rows[0]["Proj_Name"].ToString();
                    else
                        cmd.Parameters.Add("@Proj_Name", System.Data.SqlDbType.VarChar, 50).Value = ProjectName;
                }


                if ((InputTable.Columns.Contains("idProject")) && (InputTable.Rows.Count > 0))
                    cmd.Parameters.Add("@idProject", System.Data.SqlDbType.Int).Value = InputTable.Rows[0]["idProject"].ToString();
                else 
                    cmd.Parameters.Add("@idProject", System.Data.SqlDbType.Int).Value = ProjectId;

                cmd.Parameters.Add("@create_datetime", System.Data.SqlDbType.DateTime).Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                cmd.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime).Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                cmd.Parameters.Add("@update_user", System.Data.SqlDbType.Int).Value = nCapsPayUserId;
                cmd.Prepare();
                /*
                for (int i = 0; i < cmd.Parameters.Count; i++)
                {
                    System.Console.WriteLine("parameter#{0}, name:{1}, value:(2)", i, cmd.Parameters[i].ParameterName.ToString(), cmd.Parameters[i].Value.ToString());
                }
                */

                // ///////////////////////////////////////////////////////////////////////////////////////////////////////
                // 2015-06-24 : below is generating exceptions on wbhub when multiple projects are submitted in one upload
                try
                {
                    this.BatchId = cmd.ExecuteScalar().ToString();
                }
                catch (Exception ex9)
                {
                    System.Console.WriteLine(cmd.CommandText.ToString());
                    System.Console.WriteLine(ex9.Source);
                    System.Console.WriteLine(ex9.Message);
                    System.Console.WriteLine(ex9.StackTrace);
                }
                // ///////////////////////////////////////////////////////////////////////////////////////////////////////

                //if (reader.HasRows)
                //{
                //    DataTable dtBatchId = new DataTable();
                //    dtBatchId.Load(reader);
                //    for (int i = 0; i < dtBatchId.Columns.Count; i++)
                //    {
                //        System.Console.WriteLine("{0}, rowcount={1}\n", dtBatchId.Columns[i].ColumnName.ToString(), dtBatchId.Rows.Count);
                //        this.BatchId = dtBatchId.Rows[i]["BatchId"].ToString();
                //    }
                    //while (reader.Read())
                    //{
                        //tbxBatchId.Text = reader[0].ToString();
//                        this.BatchId = reader["BatchId"].ToString();
                    //}
                // }
                //else
               // {
                    //MessageBox.Show("Datareader returned no rows");
               // }
                // reader.Close();
                // reader.Dispose();
                cmd.Dispose();
            }
            WriteConnection.Close();
            WriteConnection.Dispose();
            return (BatchId);
        }


        public DataTable GetEmployeeSSNList(DataTable dtInput, String strColumnName, String strAlternateColumnName)
        {
            DataTable dtSSN = new DataTable();
            if (dtInput.Columns.Contains(strColumnName))
                dtSSN = dtInput.DefaultView.ToTable(true, strColumnName);
            else
                dtSSN = dtInput.DefaultView.ToTable(true, strAlternateColumnName);
            return (dtSSN);
        }


        public DataTable GetEmployeeListDistinct(DataTable dtInput, String strColumnId)
        {
            DataTable dtOutput = new DataTable();
            DataTable dtEmployeesOutput = new DataTable();
            DataTable dtTemp = new DataTable();
            dtTemp = dtInput.Copy();
            // System.Console.WriteLine("input column count before: {0}", dtTemp.Columns.Count);
            // System.Console.WriteLine("input rows count before: {0}", dtTemp.Rows.Count);
/*            cannot use this: removing a column invalidates the foreach()
           foreach (DataColumn dcCol in dtTemp.Columns)
            {
                if (dcCol.ColumnName.Equals(strColumnId))
                {
                    continue;
                }
                else
                    dtTemp.Columns.Remove(dcCol);
            }
*/
            for (int i = 0; i < dtTemp.Columns.Count; i++)
            {
                // System.Console.WriteLine("input column counter: {0} {1}", i, dtTemp.Columns[i].ColumnName);
                if (dtTemp.Columns[i].ColumnName.Equals(strColumnId))
                {
                    continue;
                }
                else
                {
                    dtTemp.Columns.RemoveAt(i);
                    i--;
                }
                if (i >= dtTemp.Columns.Count)
                    break;
            }
            dtTemp.AcceptChanges();
            // System.Console.WriteLine("input column count after: {0}", dtTemp.Columns.Count);
            // System.Console.WriteLine("input rows count before: {0}", dtTemp.Rows.Count);
            dtOutput = dtTemp.DefaultView.ToTable(true);
            // System.Console.WriteLine("output column count after: {0}", dtOutput.Columns.Count);
            // System.Console.WriteLine("output rows count before: {0}", dtOutput.Rows.Count);


            // System.Console.WriteLine("output rows count after: {0}", dtEmployeesOutput.Rows.Count);
            for (int i = 0; i < dtOutput.Rows.Count; i++)
            {
                DataTable dtEmployee = GetEmployee((int)dtOutput.Rows[i]["idEor"], dtOutput.Rows[i]["SSN"].ToString().Trim(), dtOutput.Rows[i][strColumnId].ToString().Trim());
                if (i == 0)
                {
                    dtEmployeesOutput = dtEmployee.Copy();
                }
                else
                {
                    if (dtEmployee.Rows.Count > 0)
                    {
                        DataRow drInput = dtEmployee.Rows[0];
                        dtEmployeesOutput.ImportRow(drInput);
                    }
                }
            }
            // System.Console.WriteLine("output rows count after: {0}", dtEmployeesOutput.Rows.Count);

            return (dtEmployeesOutput);
        }


        public DataTable GetEmployee(int idEor, String strSSN, String strEmployeeId)
        {
            strSSN = strSSN.Trim();
            String strEmployeeLookup = "";
            String strEor = " AND ee.ideor = " + idEor.ToString() + " ";

            if (idEor == 0)
                strEor = "";

            strSSN.Trim().Replace("-", "");

            if (
                (this.InputFormat.Trim().Equals("WB-WARN23")) ||
                (this.InputFormat.Trim().Equals("Warner Brothers (Angel City)")) ||
                (this.InputFormat.Trim().Equals("WB-WARN23-AC")) ||
                (this.InputFormat.Trim().Equals("WB-HUB"))
            )
            {
                strEmployeeLookup = " AND (ee.ideor = " + idEor.ToString() + ")  AND (ee.home_venue like '%AC-@ssn%' OR ee.home_venue like '%WB-@ssn%' )";
            }
            else if ((this.InputFormat.Trim().Equals("Warner Brothers (On-Air)")) || (this.InputFormat.Trim().Equals("WB-WARN23-OA")))
            {
                strEmployeeLookup = " AND (ee.ideor = " + idEor.ToString() + ") AND ee.home_venue LIKE '%OA-@ssn%' ";
            }
            else if ((this.InputFormat.Trim().Equals("BLUEPRINT", StringComparison.InvariantCultureIgnoreCase)) || (this.InputFormat.Trim().Equals("BLUE-PRINT", StringComparison.InvariantCultureIgnoreCase)))
            {
                strEmployeeLookup = " AND (ee.ideor = " + idEor.ToString() + ") AND ee.home_venue LIKE 'BP-@ssn%' ";
            }
            else if ((strEmployeeId.Trim().Length > 0))
            {
                strEmployeeLookup = " AND (ee.ideor = " + idEor.ToString() + ") AND ee.Alternate_Employee_ID = '@alternate_employee_id' ";
                strSSN = strSSN.Replace("-", "");
            }
            else
            {
                strEmployeeLookup = " AND (ee.ideor = " + idEor.ToString() + ") AND ee.SSN = '@ssn' ";
                strSSN = strSSN.Replace("-", "");
            }
            DataTable dtEmployee = new DataTable();

            string o_strSQL = "SELECT eo_eor_employee.ideor, " +
                "ISNULL(eo_eor_employee.ideor_loan_out_corp, 0) ideor_loan_out_corp, " +
                "eo_eor_employee.last_name,  " +
                "eo_eor_employee.first_name,  " +
                "eo_eor_employee.middle_initial, " +
                "eo_eor_employee.SSN, eo_eor_employee.status, " +
                "eo_eor_employee_address.address_1, " +
                "eo_eor_employee_address.address_2, " +
                "eo_eor_employee_address.city, " +
                "eo_eor_employee_address.state, " +
                "eo_eor_employee_address.zip, " +
                "eo_eor_employee_address.country " +
                "FROM eo_eor_employee  " +
                "LEFT JOIN eo_eor_employee_address  " +
                "  ON eo_eor_employee.ideor_employee = eo_eor_employee_address.ideor_employee " +
                "WHERE eo_eor_employee.Deleted = 0  AND eo_eor_employee_address.Deleted = 0 " +
                " AND eo_eor_employee.SSN = '@ssn' ";




            string o_strSQL1 = "SELECT eo_eor_employee.ideor, " +
                 "ISNULL(eo_eor_employee.ideor_loan_out_corp, 0) ideor_loan_out_corp, " +
                "eo_eor_employee.last_name, " +
                "eo_eor_employee.first_name,  " +
                "eo_eor_employee.middle_initial, " +
                "eo_eor_employee.SSN,  " +
                "aa_employee_type.employee_type,  " +
                "eo_eor_employee.status, " +
                "eo_eor_employee_address.address_1, " +
                "eo_eor_employee_address.address_2, " +
                "eo_eor_employee_address.city, " +
                "eo_eor_employee_address.state, " +
                "eo_eor_employee_address.zip, " +
                "eo_eor_employee_address.country, " +
                "eo_eor_employee.phone1, " +
                "eo_eor_employee.gender, " +
                "eo_eor_employee.ethnicity, " +
                "SPACE(2) AS EE01_Class, " +
                "eo_eor_employee.birth_date, " +
                "eo_eor_employee.hire_date, " +
                "SPACE(10) AS rehire_date, " +
                "SPACE(10) AS service_date, " +
                "eo_eor_employee.term_date, " +
                "SPACE(10) AS cunionno, " +
                "SPACE(2) AS tax_state, " +
                "SPACE(2) AS eligible_for_rehire, " +
                "eo_eor_employee_w4_fed.filing_status AS marital_status, " +
                "eo_eor_employee_w4_fed.num_allowances AS allowances, " +
                "eo_eor_loan_out_corp.fed_id as corp_fed_id, " +
                "eo_eor_loan_out_corp.corp_name as corp_name, " +
                "eo_eor_loan_out_corp.address_1 as corp_address_1, " +
                "eo_eor_loan_out_corp.address_2 as corp_address_2, " +
                "eo_eor_loan_out_corp.city as corp_city, " +
                "eo_eor_loan_out_corp.state as corp_state, " +
                "eo_eor_loan_out_corp.zip as corp_zip, " +
                "eo_eor_loan_out_corp.country as corp_country, " +
                "eo_eor_employee.ideor_employee, " +
                "NULL AS idEmployee, eo_eor_employee.home_venue " +
                "FROM eo_eor_employee  " +
                "LEFT JOIN eo_eor_employee_address  " +
                "ON eo_eor_employee.ideor_employee = eo_eor_employee_address.ideor_employee " +
                "LEFT JOIN eo_eor_loan_out_corp ON eo_eor_loan_out_corp.ideor_loan_out_corp = eo_eor_employee.ideor_loan_out_corp " +
                "LEFT JOIN aa_employee_type ON aa_employee_type.idemployee_type = eo_eor_employee.idemployee_type " +
                "LEFT JOIN eo_eor_employee_w4_fed ON eo_eor_employee_w4_fed.ideor_employee = eo_eor_employee.ideor_employee " + 
                "WHERE eo_eor_employee.Deleted = 0  AND eo_eor_employee_address.Deleted = 0  " +
                strEmployeeLookup + 
                " ORDER BY eo_eor_employee_address.effective_date DESC";


            String strSQL = " SELECT ee.ideor, " +
            "    ISNULL(ee.ideor_loan_out_corp, 0) ideor_loan_out_corp,  " +
            "    ee.last_name,  " +
            "    ee.first_name,   " +
            "    ee.middle_initial,  " +
            "    ee.SSN,   " +
            "    aa_employee_type.employee_type,   " +
            "    ee.status,  " +
            " addr.address_1, " +
            " addr.address_2, " +
            " addr.city, " +
            " addr.state, " +
            " addr.zip, " +
            " addr.country, " +
            "    ee.phone1,  " +
            "    ee.gender,  " +
            "    ee.ethnicity,  " +
            "    SPACE(2) AS EE01_Class,  " +
            "    ee.birth_date,  " +
            "    ee.hire_date,  " +
            "    SPACE(10) AS rehire_date,  " +
            "    SPACE(10) AS service_date,  " +
            "    ee.term_date,  " +
            "    SPACE(10) AS cunionno,  " +
            "    SPACE(2) AS tax_state,  " +
            "    SPACE(2) AS eligible_for_rehire,  " +
            "    w4.marital_status AS marital_status,  " +
            "    w4.allowances AS allowances,  " +
            "    eo_eor_loan_out_corp.fed_id AS corp_fed_id,  " +
            "    eo_eor_loan_out_corp.corp_name AS corp_name,  " +
            "    eo_eor_loan_out_corp.address_1 AS corp_address_1, " +
            "    eo_eor_loan_out_corp.address_2 AS corp_address_2,  " +
            "    eo_eor_loan_out_corp.city AS corp_city,  " +
            "    eo_eor_loan_out_corp.state AS corp_state,  " +
            "    eo_eor_loan_out_corp.zip AS corp_zip,  " +
            "    eo_eor_loan_out_corp.country AS corp_country,  " +
            "    ee.ideor_employee,  " +
            "    NULL AS idEmployee,  " +
            "    ee.home_venue  " +
            "    FROM eo_eor_employee ee   " +
            "    LEFT JOIN eo_eor_loan_out_corp ON eo_eor_loan_out_corp.ideor_loan_out_corp = ee.ideor_loan_out_corp  " +
            "       AND ee.ideor = " + idEor.ToString() + " " + 
            "    LEFT JOIN aa_employee_type ON aa_employee_type.idemployee_type = ee.idemployee_type  " +
            "    LEFT JOIN " +
            " ( " +
            " SELECT TOP 1 a.ideor_employee, " +
            "	a.filing_status AS marital_status,  " +
            "	a.num_allowances AS allowances " +
            " FROM eo_eor_employee ee " +
            "	LEFT JOIN eo_eor_employee_w4_fed a  ON a.ideor_employee = ee.ideor_employee " +
            // "	AND ee.ssn = '@ssn' " +
            strEmployeeLookup +
            strEor + 
            "	AND a.Deleted = 0 " +
            "	AND a.ideor_employee = ee.ideor_employee  " +
            "	AND effective_date =  " +
            "	(SELECT MAX(effective_date) effective_date " +
            "	FROM eo_eor_employee  ee LEFT JOIN " +
            "		eo_eor_employee_w4_fed a ON ee.ideor_employee = a.ideor_employee  " +
            "			AND a.Deleted = 0 " +
            strEor +
            // "			AND ee.ssn = '@ssn' " +
            strEmployeeLookup +
            "	) " +
            "	 " +
            " ) w4 " +
            " ON w4.ideor_employee = ee.ideor_employee " +
            " JOIN  " +
            " ( " +
            "	 SELECT TOP 1 a.ideor_employee, " +
            "		a.address_1,  " +
            "		a.address_2,  " +
            "		a.city,  " +
            "		a.state,  " +
            "		a.zip,  " +
            "		a.country " +
            "	FROM eo_eor_employee ee   " +
            "		JOIN  eo_eor_employee_address a ON a.ideor_employee = ee.ideor_employee " +
                        strEor +
            // "		AND ee.ssn = '@ssn' " +
            strEmployeeLookup +
            "		AND a.Deleted = 0 " +
            "		AND a.ideor_employee = ee.ideor_employee  " +
            "		AND effective_date =  " +
            "		(SELECT MAX(effective_date) effective_date " +
            "		FROM eo_eor_employee  ee JOIN " +
            "			eo_eor_employee_address a ON ee.ideor_employee = a.ideor_employee  " +
                        strEor +
            "				AND a.Deleted = 0 " +
            // "				AND ee.ssn = '@ssn' " +
            strEmployeeLookup +
            "			WHERE address_type = 'P' " +
            "		) " +
            "		 " +
            " ) addr " +
            " ON addr.ideor_employee = ee.ideor_employee " +
            " WHERE ee.Deleted = 0 " + strEmployeeLookup + strEor;




            strSQL = " SELECT ee.ideor, " +
            "    ISNULL(ee.ideor_loan_out_corp, 0) ideor_loan_out_corp,  " +
            "    ee.last_name,  " +
            "    ee.first_name,   " +
            "    ee.middle_initial,  " +
            "    ee.SSN,   " +
            "    aa_employee_type.employee_type,   " +
            "    ee.status,  " +
            " addr.address_1, " +
            " addr.address_2, " +
            " addr.city, " +
            " addr.state, " +
            " addr.zip, " +
            " addr.country, " +
            "    ee.phone1,  " +
            "    ee.gender,  " +
            "    ee.ethnicity,  " +
            "    SPACE(2) AS EE01_Class,  " +
            "    ee.birth_date,  " +
            "    ee.hire_date,  " +
            "    SPACE(10) AS rehire_date,  " +
            "    SPACE(10) AS service_date,  " +
            "    ee.term_date,  " +
            "    SPACE(10) AS cunionno,  " +
            "    SPACE(2) AS tax_state,  " +
            "    SPACE(2) AS eligible_for_rehire,  " +
            "    w4.marital_status AS marital_status,  " +
            "    w4.allowances AS allowances,  " +
            "    eo_eor_loan_out_corp.fed_id AS corp_fed_id,  " +
            "    eo_eor_loan_out_corp.corp_name AS corp_name,  " +
            "    eo_eor_loan_out_corp.address_1 AS corp_address_1, " +
            "    eo_eor_loan_out_corp.address_2 AS corp_address_2,  " +
            "    eo_eor_loan_out_corp.city AS corp_city,  " +
            "    eo_eor_loan_out_corp.state AS corp_state,  " +
            "    eo_eor_loan_out_corp.zip AS corp_zip,  " +
            "    eo_eor_loan_out_corp.country AS corp_country,  " +
            "    ee.ideor_employee,  " +
            "    NULL AS idEmployee,  " +
            "    ee.home_venue  " +
            "    FROM eo_eor_employee ee   " +
            "    LEFT JOIN eo_eor_loan_out_corp ON eo_eor_loan_out_corp.ideor_loan_out_corp = ee.ideor_loan_out_corp  " +
            "       AND ee.ideor = " + idEor.ToString() + " " + 
            "    LEFT JOIN aa_employee_type ON aa_employee_type.idemployee_type = ee.idemployee_type  " +
            "    LEFT JOIN " +
            " ( " +
            " SELECT TOP 1 a.ideor_employee, " +
            "	a.filing_status AS marital_status,  " +
            "	a.num_allowances AS allowances " +
            " FROM eo_eor_employee ee " +
            "	LEFT JOIN eo_eor_employee_w4_fed a  ON a.ideor_employee = ee.ideor_employee " +
            // "	AND ee.ssn = '@ssn' " +
            strEmployeeLookup +
            strEor + 
            "	AND a.Deleted = 0 " +
            "	AND a.ideor_employee = ee.ideor_employee  " +
            "	AND effective_date =  " +
            "	(SELECT MAX(effective_date) effective_date " +
            "	FROM eo_eor_employee  ee LEFT JOIN " +
            "		eo_eor_employee_w4_fed a ON ee.ideor_employee = a.ideor_employee  " +
            "			AND a.Deleted = 0 " +
            strEor +
            // "			AND ee.ssn = '@ssn' " +
            strEmployeeLookup +
            "	) " +
            "	 " +
            " ) w4 " +
            " ON w4.ideor_employee = ee.ideor_employee " +
            " JOIN  " +
            " ( " +
            "	 SELECT TOP 1 a.ideor_employee, " +
            "		a.address_1,  " +
            "		a.address_2,  " +
            "		a.city,  " +
            "		a.state,  " +
            "		a.zip,  " +
            "		a.country " +
            "	FROM eo_eor_employee ee   " +
            "		JOIN  eo_eor_employee_address a ON a.ideor_employee = ee.ideor_employee " +
                        strEor +
            // "		AND ee.ssn = '@ssn' " +
            strEmployeeLookup +
            "		AND a.Deleted = 0 " +
            "		AND a.ideor_employee = ee.ideor_employee  " +
            "		AND effective_date =  " +
            "		(SELECT MAX(effective_date) effective_date " +
            "		FROM eo_eor_employee  ee JOIN " +
            "			eo_eor_employee_address a ON ee.ideor_employee = a.ideor_employee  " +
                        strEor +
            "				AND a.Deleted = 0 " +
            // "				AND ee.ssn = '@ssn' " +
            strEmployeeLookup +
            "			WHERE address_type = 'P' " +
            "		) " +
            "		 " +
            " ) addr " +
            " ON addr.ideor_employee = ee.ideor_employee " +
            " WHERE ee.Deleted = 0 " + strEmployeeLookup + strEor;


            String strEmptyRowQuery = 
            " SELECT ee.ideor,     ISNULL(ee.ideor_loan_out_corp, 0) ideor_loan_out_corp,      " +
            " ee.last_name,      ee.first_name,       ee.middle_initial,      ee.SSN,       " +
            " aa_employee_type.employee_type,       ee.status,   " +
            " ISNULL(eo_eor_loan_out_corp.address_1, SPACE(50)) AS address_1,  " +
            " ISNULL(eo_eor_loan_out_corp.address_2, SPACE(50)) AS address_2,  " +
            " ISNULL(eo_eor_loan_out_corp.city, SPACE(50)) AS city,  " +
            " ISNULL(eo_eor_loan_out_corp.state, SPACE(2)) AS state, " +
            " ISNULL(eo_eor_loan_out_corp.zip, SPACE(10)) AS zip,  " +
            " ISNULL(eo_eor_loan_out_corp.country, SPACE(2)) AS country,  " +   
            " ee.phone1,      ee.gender,      ee.ethnicity,      SPACE(2) AS EE01_Class,      " +
            " ee.birth_date,      ee.hire_date,      SPACE(10) AS rehire_date,      SPACE(10) AS service_date,      " +
            " ee.term_date,      CONCAT('NON', SPACE(7)) AS cunionno,      SPACE(2) AS tax_state,      " +
            " SPACE(2) AS eligible_for_rehire,      CONVERT(VARCHAR(2), 'S') AS marital_status,      " +
            " CONVERT(SMALLINT, 1) AS allowances,      eo_eor_loan_out_corp.fed_id AS corp_fed_id,    " +  
            " eo_eor_loan_out_corp.corp_name AS corp_name,      eo_eor_loan_out_corp.address_1 AS corp_address_1,     " +
            " eo_eor_loan_out_corp.address_2 AS corp_address_2,      eo_eor_loan_out_corp.city AS corp_city,      " +
            " eo_eor_loan_out_corp.state AS corp_state,      eo_eor_loan_out_corp.zip AS corp_zip,      eo_eor_loan_out_corp.country AS corp_country,      " +
            " ee.ideor_employee,      NULL AS idEmployee,      ee.home_venue      " +
            " FROM eo_eor_employee ee       LEFT JOIN eo_eor_loan_out_corp ON eo_eor_loan_out_corp.ideor_loan_out_corp = ee.ideor_loan_out_corp  " +
            strEor + strEmployeeLookup + 
            " LEFT JOIN aa_employee_type ON aa_employee_type.idemployee_type = ee.idemployee_type      " +
            " WHERE ee.Deleted = 0  " +
            strEmployeeLookup + strEor ;

            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strEmployeeLookup = " AND (ee.eor_id = " + idEor.ToString() + ") AND eem.SSN = '@ssn' ";
                strSSN = strSSN.Replace("-", "");
                strEor = " AND ee.eor_id = " + idEor.ToString() + " ";
                if (idEor == 0)
                {
                    strEor = "";
                    strEmployeeLookup = " AND eem.SSN = '@ssn' ";
                }
                if (
                    (this.InputFormat.Trim().Equals("WB-WARN23")) ||
                    (this.InputFormat.Trim().Equals("Warner Brothers (Angel City)")) ||
                    (this.InputFormat.Trim().Equals("WB-WARN23-AC")) ||
                    (this.InputFormat.Trim().Equals("WB-HUB"))
                )
                {
                    strEmployeeLookup = " AND (ee.eor_id = " + idEor.ToString() + ")  AND (eem.home_venue like '%AC-@ssn%' OR eem.home_venue like '%WB-@ssn%' )";
                }
                else if ((this.InputFormat.Trim().Equals("Warner Brothers (On-Air)")) || (this.InputFormat.Trim().Equals("WB-WARN23-OA")))
                {
                    strEmployeeLookup = " AND (ee.eor_id = " + idEor.ToString() + ") AND eem.home_venue LIKE '%OA-@ssn%' ";
                }
                else if ((this.InputFormat.Trim().Equals("BLUEPRINT", StringComparison.InvariantCultureIgnoreCase)) || (this.InputFormat.Trim().Equals("BLUE-PRINT", StringComparison.InvariantCultureIgnoreCase)))
                {
                    strEmployeeLookup = " AND (ee.eor_id = " + idEor.ToString() + ") AND eem.home_venue LIKE 'BP-@ssn%' ";
                }
                else
                {
                    if ((strEmployeeId.Trim().Length > 0))
                    {
                        if (idEor == 0)
                        {
                            strEmployeeLookup = " AND eem.alternate_employee_id = '@alternate_employee_id' ";
  //                          strSSN = strSSN.Replace("-", "");
                        }
                        else
                        {
                            strEmployeeLookup = " AND (ee.eor_id = " + idEor.ToString() + ") AND eem.alternate_employee_id = '@alternate_employee_id' ";
//                            strSSN = strSSN.Replace("-", "");
                        }
                    }
                    else
                    {
                        if (idEor == 0)
                        {
                            strEmployeeLookup = " AND eem.SSN = '@ssn' ";
                            strSSN = strSSN.Replace("-", "");
                        }
                        else
                        {
                            strEmployeeLookup = " AND (ee.eor_id = " + idEor.ToString() + ") AND eem.SSN = '@ssn' ";
                            strSSN = strSSN.Replace("-", "");
                        }
                    }

                }

                strSQL = " SELECT ee.eor_id, " +
                "    ISNULL(ee.eor_loan_out_corp_id, 0) eor_loan_out_corp_id,  " +
                "    ee.last_name,  " +
                "    ee.first_name,   " +
                "    ee.middle_initial,  " +
                "    ee.SSN,   " +
                "    aa_employee_type.employee_type,   " +
                "    ee.status,  " +
                " addr.address_1, " +
                " addr.address_2, " +
                " addr.city, " +
                " addr.state, " +
                " addr.zip, " +
                " addr.country, " +
                "    ee.phone1,  " +
                "    ee.gender,  " +
                "    ee.ethnicity,  " +
                "    SPACE(2) AS EE01_Class,  " +
                "    ee.birth_date,  " +
                "    ee.eor_hire_date,  " +
                "    SPACE(10) AS rehire_date,  " +
                "    SPACE(10) AS service_date,  " +
                "    ee.term_date,  " +
                "    SPACE(10) AS cunionno,  " +
                "    SPACE(2) AS tax_state,  " +
                "    SPACE(2) AS eligible_for_rehire,  " +
                "    w4.marital_status AS marital_status,  " +
                "    w4.allowances AS allowances,  " +
                "    eo_eor_loan_out_corp.fed_id AS corp_fed_id,  " +
                "    eo_eor_loan_out_corp.corp_name AS corp_name,  " +
                "    eo_eor_loan_out_corp.address_1 AS corp_address_1, " +
                "    eo_eor_loan_out_corp.address_2 AS corp_address_2,  " +
                "    eo_eor_loan_out_corp.city AS corp_city,  " +
                "    eo_eor_loan_out_corp.state AS corp_state,  " +
                "    eo_eor_loan_out_corp.zip AS corp_zip,  " +
                "    eo_eor_loan_out_corp.country AS corp_country,  " +
                "    ee.eor_employee_id,  " +
                "    NULL AS Employee_Id,  " +
                "    eem.home_venue  " +
                "    FROM capspay.eo_eor_employee ee   " +
                "   JOIN capspay.eo_eor_employee_master eem ON eem.eor_employee_master_id = ee.eor_employee_master_id and eem.Is_Deleted = 0      " +
                "    LEFT JOIN capspay.eo_eor_loan_out_corp ON eo_eor_loan_out_corp.eor_loan_out_corp_id = ee.eor_loan_out_corp_id  " +
                "       AND ee.ideor = " + idEor.ToString() + " " +
                "    LEFT JOIN capspay.aa_employee_type ON aa_employee_type.employee_type_id = ee.employee_type_id  " +
                "    LEFT JOIN " +
                " ( " +
                " SELECT TOP 1 a.eor_employee_id, " +
                "	a.filing_status AS marital_status,  " +
                "	a.num_allowances AS allowances " +
                " FROM capspay.eo_eor_employee ee " +
                "   JOIN capspay.eo_eor_employee_master eem ON eem.eor_employee_master_id = ee.eor_employee_master_id and eem.Is_Deleted = 0      " +
                "	LEFT JOIN capspay.eo_eor_employee_w4_fed a  ON a.eor_employee_id = ee.eor_employee_id " +
                    // "	AND ee.ssn = '@ssn' " +
                strEmployeeLookup +
                strEor +
                "	AND a.Is_Deleted = 0 " +
                "	AND a.eor_employee_id = ee.eor_employee_id  " +
                "	AND effective_date =  " +
                "	(SELECT MAX(effective_date) effective_date " +
                "	FROM capspay.eo_eor_employee  ee LEFT JOIN " +
                "		capspay.eo_eor_employee_w4_fed a ON ee.eor_employee_id = a.eor_employee_id  " +
                "			AND a.Is_Deleted = 0 " +
                strEor +
                    // "			AND ee.ssn = '@ssn' " +
                strEmployeeLookup +
                "	) " +
                "	 " +
                " ) w4 " +
                " ON w4.eor_employee_id = ee.eor_employee_id " +
                " JOIN  " +
                " ( " +
                "	 SELECT TOP 1 a.eor_employee_id, " +
                "		a.address_1,  " +
                "		a.address_2,  " +
                "		a.city,  " +
                "		a.state,  " +
                "		a.zip,  " +
                "		a.country, " +
                "		a.phone " +
                "	FROM capspay.eo_eor_employee ee   " +
               "   JOIN capspay.eo_eor_employee_master eem ON eem.eor_employee_master_id = ee.eor_employee_master_id and eem.Is_Deleted = 0      " +
                "		JOIN  capspay.eo_eor_employee_address a ON a.eor_employee_id = ee.eor_employee_id " +
                            strEor +
                    // "		AND ee.ssn = '@ssn' " +
                strEmployeeLookup +
                "		AND a.Is_Deleted = 0 " +
                "		AND a.eor_employee_id = ee.eor_employee_id  " +
                "		AND effective_date =  " +
                "		(SELECT MAX(effective_date) effective_date " +
                "		FROM capspay.eo_eor_employee  ee  " +
                "       JOIN capspay.eo_eor_employee_master eem ON eem.eor_employee_master_id = ee.eor_employee_master_id and eem.Is_Deleted = 0      " +
                "	    JOIN capspay.eo_eor_employee_address a ON ee.eor_employee_id = a.eor_employee_id  " +
                            strEor +
                "				AND a.Is_Deleted = 0 " +
                    // "				AND ee.ssn = '@ssn' " +
                strEmployeeLookup +
                "			WHERE addr_type = 'P' " +
                "		) " +
                "		 " +
                " ) addr " +
                " ON addr.eor_employee_id = ee.eor_employee_id " +
                " WHERE ee.Is_Deleted = 0 " + strEmployeeLookup + strEor;




                strSQL = " SELECT ee.eor_id, " +
                "    ISNULL(ee.eor_loan_out_corp_id, 0) eor_loan_out_corp_id,  " +
                "    eem.last_name,  " +
                "    eem.first_name,   " +
                "    eem.middle_initial,  " +
                "    eem.SSN,   " +
                "    aa_employee_type.employee_type,   " +
                "    ee.status,  " +
                " addr.Addr_Line_1, " +
                " addr.Addr_Line_2, " +
                " addr.city, " +
                " addr.state, " +
                " addr.zip, " +
                " addr.country, " +
                "    addr.phone,  " +
                "    eem.gender,  " +
                "    eem.ethnicity,  " +
                "    SPACE(2) AS EE01_Class,  " +
                "    eem.birth_date,  " +
                "    ee.eor_hire_date,  " +
                "    SPACE(10) AS rehire_date,  " +
                "    SPACE(10) AS service_date,  " +
                "    ee.term_date,  " +
                "    SPACE(10) AS cunionno,  " +
                "    SPACE(2) AS tax_state,  " +
                "    SPACE(2) AS eligible_for_rehire,  " +
                "    w4.marital_status AS marital_status,  " +
                "    w4.allowances AS allowances,  " +
                "    eo_eor_loan_out_corp.fed_id AS corp_fed_id,  " +
                "    eo_eor_loan_out_corp.corp_name AS corp_name,  " +
                "    eo_eor_loan_out_corp.Addr_Line_1 AS corp_address_1, " +
                "    eo_eor_loan_out_corp.Addr_Line_2 AS corp_address_2,  " +
                "    eo_eor_loan_out_corp.city AS corp_city,  " +
                "    eo_eor_loan_out_corp.state AS corp_state,  " +
                "    eo_eor_loan_out_corp.zip AS corp_zip,  " +
                "    eo_eor_loan_out_corp.country AS corp_country,  " +
                "    ee.eor_employee_id,  " +
                "    NULL AS Employee_id,  " +
                "    eem.home_venue  " +
                "    FROM capspay.eo_eor_employee ee   " +
                "    join capspay.eo_eor_employee_master eem ON ee.eor_employee_master_id = eem.eor_employee_master_id AND ee.Is_Deleted = 0 and eem.Is_Deleted = 0   " +
                "    LEFT JOIN capspay.eo_eor_loan_out_corp ON eo_eor_loan_out_corp.eor_loan_out_corp_id = ee.eor_loan_out_corp_id  " +
                "       AND ee.eor_id = " + idEor.ToString() + " " +
                "    LEFT JOIN capspay.aa_employee_type ON aa_employee_type.employee_type_id = ee.employee_type_id  " +
                "    LEFT JOIN " +
                " ( " +
                " SELECT TOP 1 a.eor_employee_id, " +
                "	a.filing_status AS marital_status,  " +
                "	a.num_allowances AS allowances " +
                " FROM capspay.eo_eor_employee ee " +
                "   JOIN capspay.eo_eor_employee_master eem ON eem.eor_employee_master_id = ee.eor_employee_master_id and eem.Is_Deleted = 0      " +
                "	LEFT JOIN capspay.eo_eor_employee_w4_fed a  ON a.eor_employee_id = ee.eor_employee_id " +
                    // "	AND ee.ssn = '@ssn' " +
                strEmployeeLookup +
                strEor +
                "	AND a.Is_Deleted = 0 " +
                "	AND a.eor_employee_id = ee.eor_employee_id  " +
                "	AND effective_date =  " +
                "	(SELECT MAX(effective_date) effective_date " +
                "	FROM capspay.eo_eor_employee  ee LEFT JOIN " +
                "		capspay.eo_eor_employee_w4_fed a ON ee.eor_employee_id = a.eor_employee_id  " +
                "			AND a.Is_Deleted = 0 " +
                strEor +
                    // "			AND ee.ssn = '@ssn' " +
                strEmployeeLookup +
                "	) " +
                "	 " +
                " ) w4 " +
                " ON w4.eor_employee_id = ee.eor_employee_id " +
                " JOIN  " +
                " ( " +
                "	 SELECT TOP 1 a.eor_employee_id, " +
                "		a.Addr_Line_1,  " +
                "		a.Addr_Line_2,  " +
                "		a.city,  " +
                "		a.state,  " +
                "		a.zip,  " +
                "		a.country, " +
                "		a.phone " +
                "	FROM capspay.eo_eor_employee ee   " +
                "   JOIN capspay.eo_eor_employee_master eem ON eem.eor_employee_master_id = ee.eor_employee_master_id and eem.Is_Deleted = 0      " +
                "		JOIN  capspay.eo_eor_employee_address a ON a.eor_employee_id = ee.eor_employee_id " +
                            strEor +
                    // "		AND ee.ssn = '@ssn' " +
                strEmployeeLookup +
                "		AND a.Is_Deleted = 0 " +
                "		AND a.eor_employee_id = ee.eor_employee_id  " +
                "		AND effective_date =  " +
                "		(SELECT MAX(effective_date) effective_date " +
                "		FROM capspay.eo_eor_employee  ee " +
                "       JOIN capspay.eo_eor_employee_master eem ON eem.eor_employee_master_id = ee.eor_employee_master_id and eem.Is_Deleted = 0      " +
                "			JOIN capspay.eo_eor_employee_address a ON ee.eor_employee_id = a.eor_employee_id  " +
                            strEor +
                "				AND a.Is_Deleted = 0 " +
                    // "				AND ee.ssn = '@ssn' " +
                strEmployeeLookup +
                "			WHERE addr_type = 'P' " +
                "		) " +
                "		 " +
                " ) addr " +
                " ON addr.eor_employee_id = ee.eor_employee_id " +
                " WHERE ee.Is_Deleted = 0 " + strEmployeeLookup + strEor;


                strEmptyRowQuery =
                " SELECT ee.eor_id,     ISNULL(ee.eor_loan_out_corp_id, 0) eor_loan_out_corp_id,      " +
                " eem.last_name,      eem.first_name,       eem.middle_initial,      eem.SSN,       " +
                " aa_employee_type.employee_type,       ee.status,   " +
                " ISNULL(eo_eor_loan_out_corp.Addr_Line_1, SPACE(50)) AS addr_line_1,  " +
                " ISNULL(eo_eor_loan_out_corp.Addr_Line_2, SPACE(50)) AS addr_line_2,  " +
                " ISNULL(eo_eor_loan_out_corp.city, SPACE(50)) AS city,  " +
                " ISNULL(eo_eor_loan_out_corp.state, SPACE(2)) AS state, " +
                " ISNULL(eo_eor_loan_out_corp.zip, SPACE(10)) AS zip,  " +
                " ISNULL(eo_eor_loan_out_corp.country, SPACE(2)) AS country,  " +
                " eem.phone1,      eem.gender,      eem.ethnicity,      SPACE(2) AS EE01_Class,      " +
                " eem.birth_date,      ee.eor_hire_date,      SPACE(10) AS rehire_date,      SPACE(10) AS service_date,      " +
                " ee.term_date,      CONCAT('NON', SPACE(7)) AS cunionno,      SPACE(2) AS tax_state,      " +
                " SPACE(2) AS eligible_for_rehire,      CONVERT(VARCHAR(2), 'S') AS marital_status,      " +
                " CONVERT(SMALLINT, 1) AS allowances,      eo_eor_loan_out_corp.fed_id AS corp_fed_id,    " +
                " eo_eor_loan_out_corp.corp_name AS corp_name,      eo_eor_loan_out_corp.addr_line_1 AS corp_address_1,     " +
                " eo_eor_loan_out_corp.addr_line_2 AS corp_address_2,      eo_eor_loan_out_corp.city AS corp_city,      " +
                " eo_eor_loan_out_corp.state AS corp_state,      eo_eor_loan_out_corp.zip AS corp_zip,      eo_eor_loan_out_corp.country AS corp_country,      " +
                " ee.eor_employee_id,      NULL AS Employee_Id,      eem.home_venue      " +
                " FROM capspay.eo_eor_employee ee       LEFT JOIN capspay.eo_eor_loan_out_corp ON eo_eor_loan_out_corp.eor_loan_out_corp_id = ee.eor_loan_out_corp_id  " +
                "   JOIN capspay.eo_eor_employee_master eem ON eem.eor_employee_master_id = ee.eor_employee_master_id and eem.Is_Deleted = 0      " +
                strEor + strEmployeeLookup +
                " LEFT JOIN capspay.aa_employee_type ON aa_employee_type.employee_type_id = ee.employee_type_id      " +
                " WHERE ee.Is_Deleted = 0  " +
                strEmployeeLookup + strEor;

            }



            String strFullQuery = "IF EXISTS ( " + strSQL + " ) " + strSQL + " ELSE " + strEmptyRowQuery;





            strSQL = strFullQuery;
            // System.Console.WriteLine("\n{0}\n", strSQL);
            // System.Console.WriteLine("\n{0}\n", strSQL);

            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }
            if (strSSN.Equals("661") || strSSN.Equals("665"))
            {
                System.Console.WriteLine("661 OR 665: \n\n\n\n\n");

            }
            ReadConnection.Open();
            if (ReadConnection.State == ConnectionState.Open)
            {
                //System.Console.WriteLine("connection open\n");
               System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = ReadConnection;
                if (strEmployeeId.Length > 0)
                    strSQL = strSQL.Replace("@alternate_employee_id", strEmployeeId);
                else
                    strSQL = strSQL.Replace("@ssn", strSSN);
                cmd.CommandText = strSQL;
                // System.Console.WriteLine("\n\n\n\n\nGetEmployee: {0}\n\n\n\n\n", strSQL);
                // cmd.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar).Value = strSSN;
                System.Console.WriteLine("GetEmployee: {0}\n", cmd.CommandText.ToString());
                System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                dtEmployee.Load(reader);
                reader.Close();
                ReadConnection.Close();
            }
            return (dtEmployee);
        }



        public DataTable GetProjectEmployee(String strSSN)
        {
            String strEmployeeLookup = "";

            if ((this.InputFormat.Trim().Equals("WB-WARN23")) || (this.InputFormat.Trim().Equals("Warner Brothers (Angel City)")) || (this.InputFormat.Trim().Equals("WB-WARN23-AC")))
            {
                strEmployeeLookup = "  AND eo_eor_employee.home_venue = 'AC-@ssn' ";
            }
            else if ((this.InputFormat.Trim().Equals("Warner Brothers (On-Air)")) || (this.InputFormat.Trim().Equals("WB-WARN23-OA")))
            {
                strEmployeeLookup = " AND eo_eor_employee.home_venue = 'OA-@ssn' ";
            }
            else
            {
                strEmployeeLookup = " AND eo_eor_employee.SSN = '@ssn' ";
                strSSN = strSSN.Replace("-", "");
            }
            DataTable dtEmployee = new DataTable();

            string strSQL = "SELECT em.idEmployee, em.idClient, em.Last_Name, " +
	            " em.First_name, em.SSN, em.wcomp_type_code,  " +
	            " em.ideor_employee, pe.idProject_employee " +
                " FROM em_employee em LEFT JOIN em_project_employee pe ON em.idEmployee = pe.idEmployee " +
	            " AND em.Deleted = 0 AND pe.Deleted = 0 " +
                " WHERE em.SSN='" + strSSN + "' " +
                strEmployeeLookup;

            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "SELECT em.Employee_Id, em.Client_Id, em.Last_Name, " +
                    " em.First_name, em.SSN, em.wcomp_type_code,  " +
                    " em.eor_employee_id, pe.Project_employee_id " +
                    " FROM capspay.em_employee em LEFT JOIN capspay.em_project_employee pe ON em.Employee_id = pe.Employee_id " +
                    " AND em.Is_Deleted = 0 AND pe.Is_Deleted = 0 " +
                    " WHERE em.SSN='" + strSSN + "' " +
                    strEmployeeLookup;
            }


            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
            if (ReadConnection.State == ConnectionState.Open)
            {
                //System.Console.WriteLine("connection open\n");
               System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = ReadConnection;
                strSQL = strSQL.Replace("@ssn", strSSN);
                cmd.CommandText = strSQL;
                // System.Console.WriteLine("GetEmployee: {0}\n", strSQL);
                // cmd.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar).Value = strSSN;
                //System.Console.WriteLine("GetEmployee: {0}\n", cmd.CommandText.ToString());
                System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                dtEmployee.Load(reader);
                reader.Close();
                ReadConnection.Close();
            }
            return (dtEmployee);
        }



        public DataTable GetEmployeeAlternateScaleRates(int idProject, String strSSN)
        {
            DataTable dtEmployeeScaleRates = new DataTable();
            String strSelect =
                " SELECT * FROM vi_incoming_interface_alternate_scale_rates " +
                " WHERE ssn='@ssn'";


            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
               strSelect = " SELECT * FROM CapsPay.vi_incoming_interface_alternate_scale_rates " +
                            " WHERE ssn='@ssn'";
            }


            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            cmdRead.CommandType = CommandType.Text;
            cmdRead.CommandText = strSelect;
            cmdRead.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar).Value = strSSN;
            cmdRead.Parameters.Add("@idProject", System.Data.SqlDbType.Int).Value = idProject;

            // System.Console.WriteLine(cmdRead.CommandText.ToString());
            /*
            for (int j = 0; j < cmdRead.Parameters.Count; j++)
            {
                System.Console.WriteLine("p[{0}].value = {1}", j, cmdRead.Parameters[j].Value.ToString());
            }
             */
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            if (reader.HasRows)
            {
                dtEmployeeScaleRates.Load(reader);
            }
            cmdRead.Dispose();
            ReadConnection.Close();
            ReadConnection.Dispose();
            return dtEmployeeScaleRates;
        }


        public DataTable GetEmployeeScaleRates(int idProject, String strSSN, String strOccCode)
        {
            DataTable dtEmployeeScaleRates = new DataTable();
            String strSelect =
                " SELECT em_project_employee.idProject, em_project_employee.idContract, " +
                " em_employee.Last_Name, em_employee.SSN, eo_eor_employee.home_venue, eo_eor_employee.home_division, eo_eor_employee.home_department, " +
                " em_occupation.*, " +
                " hg_schedule_occupation.occ_code, hg_schedule_occupation.description, hg_schedule_occupation.am_occ_code, " +
                " hg_schedule_occupation.wcomp_type_code, hg_schedule_occupation.union_occ_code   " +
                " FROM eo_eor_employee  " +
                " LEFT JOIN em_employee ON em_employee.ideor_employee = eo_eor_employee.ideor_employee   " +
                " AND eo_eor_employee.Deleted = 0 AND em_employee.Deleted = 0 " +
                " LEFT JOIN em_project_employee ON em_employee.idEmployee = em_project_employee.idEmployee   " +
                " AND em_project_employee.Deleted = 0 " +
                " LEFT JOIN em_occupation ON em_project_employee.idProject_employee = em_occupation.idProject_employee   " +
                " AND em_occupation.Deleted = 0 " +
                " LEFT JOIN hg_schedule_occupation ON hg_schedule_occupation.idScheduleOccupation = em_occupation.idScheduleOccupation " +
                " AND hg_schedule_occupation.Deleted = 0 " +
                " WHERE eo_eor_employee.ssn='@ssn' AND em_project_employee.idProject = '@idProject' AND hg_schedule_occupation.occ_code = '@occ_code' ";

            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strSelect =
               " SELECT em_project_employee.Project_Id, em_project_employee.Contract_Id, " +
               " em_employee.Last_Name, em_employee.SSN, eo_eor_employee.home_venue, eo_eor_employee.home_division, eo_eor_employee.home_department, " +
               " em_occupation.*, " +
               " hg_schedule_occupation.occ_code, hg_schedule_occupation.description, hg_schedule_occupation.am_occ_code, " +
               " hg_schedule_occupation.wcomp_type_code, hg_schedule_occupation.union_occ_code   " +
               " FROM capspay.eo_eor_employee  " +
               " LEFT JOIN capspay.em_employee ON em_employee.eor_employee_id = eo_eor_employee.eor_employee_id   " +
               " AND eo_eor_employee.Is_Deleted = 0 AND em_employee.Is_Deleted = 0 " +
               " LEFT JOIN capspay.em_project_employee ON em_employee.Employee_Id = em_project_employee.Employee_Id   " +
               " AND em_project_employee.Is_Deleted = 0 " +
               " LEFT JOIN capspay.em_occupation ON em_project_employee.Project_employee_id = em_occupation.Project_employee_id   " +
               " AND em_occupation.Is_Deleted = 0 " +
               " LEFT JOIN capspay.hg_schedule_occupation ON hg_schedule_occupation.Schedule_Occupation_Id = em_occupation.Schedule_Occupation_Id " +
               " AND hg_schedule_occupation.Is_Deleted = 0 " +
               " WHERE eo_eor_employee.ssn='@ssn' AND em_project_employee.Project_Id = '@idProject' AND hg_schedule_occupation.occ_code = '@occ_code' ";
            }
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            cmdRead.CommandType = CommandType.Text;
            cmdRead.CommandText = strSelect;
            cmdRead.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar).Value = strSSN;
            cmdRead.Parameters.Add("@idProject", System.Data.SqlDbType.Int).Value = idProject;
            cmdRead.Parameters.Add("@occ_code", System.Data.SqlDbType.VarChar).Value = strOccCode;

            // System.Console.WriteLine(cmdRead.CommandText.ToString());
            /*
            for (int j = 0; j < cmdRead.Parameters.Count; j++)
            {
                System.Console.WriteLine("p[{0}].value = {1}", j, cmdRead.Parameters[j].Value.ToString());
            }
             */
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            if (reader.HasRows)
            {
                dtEmployeeScaleRates.Load(reader);
            }
            cmdRead.Dispose();
            ReadConnection.Close();
            ReadConnection.Dispose();
            return dtEmployeeScaleRates;
        }





        public DataTable GetExceptions()
        {
            DataTable dtExceptions = new DataTable();
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if (ReadServer.Trim().Length == 0)
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId).Replace("{pwd}", this.ReadPassword);
            }
            ReadConnection.Open();
            if (ReadConnection.State == ConnectionState.Open)
            {

                System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = ReadConnection;
                cmd.CommandText = appSettings.ExceptionQuery.Replace("{INTERFACE_BATCH_ID}", this.BatchId);
                cmd.CommandType = CommandType.Text;
                cmd.Prepare();
                System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                dtExceptions.Load(reader);
                cmd.Dispose();
                ReadConnection.Close();
                ReadConnection.Dispose();
                System.Console.WriteLine(cmd.CommandText);
            }
            this.ErrorLog = dtExceptions.Copy();
            return (dtExceptions);
        }

        public void CreateEmployeeUploadFromTimecards()
        {
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
            if (this.WriteServer.Trim().Length == 0)
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
            }
            else
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
            }

            WriteConnection.Open();

            System.Data.SqlClient.SqlConnection con = new System.Data.SqlClient.SqlConnection();
            con.ConnectionString = appSettings.WriteConnectionString.Replace("{db}", appSettings.WriteDatabase).Replace("{ds}", appSettings.WriteServer);
            con.Open();
            if ((con.State == ConnectionState.Open) && (WriteConnection.State == ConnectionState.Open))
            {

                System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = con;
                cmd.CommandText = "CREATE TABLE #tmpEmployeeList (cempno CHAR(10))";
                cmd.ExecuteNonQuery();
                cmd.CommandText = "INSERT INTO #tmpEmployeeList (cempno) VALUES (@cempno)";
                cmd.Parameters.Add("@cempno", SqlDbType.Char, 10);
                cmd.Prepare();
                for (int i = 0; i < InputTable.Rows.Count; i++)
                {
                    cmd.Parameters["@cempno"].Value = InputTable.Rows[i]["SSN"].ToString();
                    cmd.Prepare();
                    cmd.ExecuteNonQuery();
                }
                cmd.CommandText = "SELECT DISTINCT vwEmployee.* FROM vwEmployee JOIN #tmpEmployeeList ON vwEmployee.cempno = #tmpEmployeeList.cempno";
                System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                if (reader.HasRows)
                {
                   System.Data.SqlClient.SqlCommand cmdWrite = new System.Data.SqlClient.SqlCommand();
                    cmdWrite.Connection = WriteConnection;
                    cmdWrite.CommandType = CommandType.Text;
                    //cmdWrite.CommandText = "INSERT INTO vi_CAPSCSVInterface_batch (file_name, description, Client_Name, Proj_Name, create_datetime) VALUES (@file_name, @description, @Client_Name, @Proj_Name, @create_datetime)";
                    cmdWrite.CommandText = "INSERT INTO vi_interface_employee ( " +
                        "id_interface_batch, ssn, first_name, last_name, middle_initial, " +
                        " employee_type, fed_id, corp_name, birth_date, address_1, " +
                        " address_2, city, state, zip, phone, " +
                        " gender, ethnicity, EEO1_class, hire_date, rehire_date, " +
                        " service_date, term_date, union_id, tax_state, eligible_for_rehire, " +
                        " marital_status, num_allowances, idEmployee, idProject_employee, ideor_employee, " +
                        " ideor_loan_out_corp, Deleted, status, msg, update_count, create_datetime, update_datetime, update_user )" +
                        " VALUES ( " +
                        " @id_interface_batch, @ssn, @first_name, @last_name, @middle_initial, " +
                        " @employee_type, @fed_id, @corp_name, @birth_date, @address_1, " +
                        " @address_2, @city, @state, @zip, @phone, " +
                        " @gender, @ethnicity, @EEO1_class, @hire_date, @rehire_date, " +
                        " @service_date, @term_date, @union_id, @tax_state, @eligible_for_rehire, " +
                        " @marital_status, @num_allowances, @idEmployee, @idProject_employee, @ideor_employee, " +
                        " @ideor_loan_out_corp, @Deleted, @status, @msg, @update_count, @create_datetime, @update_datetime, @update_user)"; // , @update_datetime, @update_user )";
                    if (this.SchemaFormat.Equals("Column_Name_Id"))
                    {
                        cmdWrite.CommandText = "INSERT INTO CapsPay.vi_interface_employee ( " +
                            " interface_batch_id, ssn, first_name, last_name, middle_initial, " +
                            " employee_type, fed_id, corp_name, birth_date, address_1, " +
                            " address_2, city, state, zip, phone, " +
                            " gender, ethnicity, EEO1_class, hire_date, rehire_date, " +
                            " service_date, term_date, union_id, tax_state, eligible_for_rehire, " +
                            " marital_status, num_allowances, Employee_Id, Project_employee_Id, eor_employee_id, " +
                            " eor_loan_out_corp_id, Is_Deleted, status, msg, update_count, created_on, updated_on, updated_by )" +
                            " VALUES ( " +
                            " @id_interface_batch, @ssn, @first_name, @last_name, @middle_initial, " +
                            " @employee_type, @fed_id, @corp_name, @birth_date, @address_1, " +
                            " @address_2, @city, @state, @zip, @phone, " +
                            " @gender, @ethnicity, @EEO1_class, @hire_date, @rehire_date, " +
                            " @service_date, @term_date, @union_id, @tax_state, @eligible_for_rehire, " +
                            " @marital_status, @num_allowances, @idEmployee, @idProject_employee, @ideor_employee, " +
                            " @ideor_loan_out_corp, @Deleted, @status, @msg, @update_count, @create_datetime, @update_datetime, @update_user)"; // , @update_datetime, @update_user )";
                    }
                    cmdWrite.Parameters.Add("@id_interface_batch", System.Data.SqlDbType.BigInt);
                    cmdWrite.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@first_name", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@last_name", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@middle_initial", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@employee_type", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@fed_id", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@corp_name", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@birth_date", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@address_1", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@address_2", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@city", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@state", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@zip", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@phone", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@gender", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@ethnicity", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@EEO1_class", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@hire_date", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@rehire_date", System.Data.SqlDbType.Date);
                    cmdWrite.Parameters.Add("@service_date", System.Data.SqlDbType.Date);
                    cmdWrite.Parameters.Add("@term_date", System.Data.SqlDbType.Date);
                    cmdWrite.Parameters.Add("@union_id", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@tax_state", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@eligible_for_rehire", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@marital_status", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@num_allowances", System.Data.SqlDbType.SmallInt);
                    cmdWrite.Parameters.Add("@idEmployee", System.Data.SqlDbType.BigInt);
                    cmdWrite.Parameters.Add("@idProject_employee", System.Data.SqlDbType.BigInt);
                    cmdWrite.Parameters.Add("@ideor_employee", System.Data.SqlDbType.BigInt);
                    cmdWrite.Parameters.Add("@ideor_loan_out_corp", System.Data.SqlDbType.BigInt);
                    cmdWrite.Parameters.Add("@Deleted", System.Data.SqlDbType.SmallInt);
                    cmdWrite.Parameters.Add("@status", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@msg", System.Data.SqlDbType.VarChar);
                    cmdWrite.Parameters.Add("@update_count", System.Data.SqlDbType.Int);
                    cmdWrite.Parameters.Add("@create_datetime", System.Data.SqlDbType.DateTime);
                    cmdWrite.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime);
                    cmdWrite.Parameters.Add("@update_user", System.Data.SqlDbType.Int);

                    //cmdWrite.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime);
                    //cmdWrite.Parameters.Add("@update_user", System.Data.SqlDbType.BigInt);
                    //cmdWrite.Parameters.Add("@file_name", System.Data.SqlDbType.VarChar).Value = tbxExcelSpreadsheetToImport.Text;
                    //cmdWrite.Parameters.Add("@description", System.Data.SqlDbType.VarChar).Value = strDescription;
                    //cmdWrite.Parameters.Add("@Client_Name", System.Data.SqlDbType.VarChar).Value = tbxCustNo.Text;
                    //cmdWrite.Parameters.Add("@Proj_Name", System.Data.SqlDbType.VarChar).Value = tbxJobNo.Text;
                    //string strNow = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                    //cmdWrite.Parameters.Add("@create_datetime", System.Data.SqlDbType.DateTime).Value = strNow;
                    cmdWrite.Prepare();
                    while (reader.Read())
                    {
                        cmdWrite.Parameters["@id_interface_batch"].Value = Convert.ToInt64(BatchId);
                        cmdWrite.Parameters["@ssn"].Value = reader["cempno"].ToString().Replace("-", "").Trim();
                        cmdWrite.Parameters["@first_name"].Value = reader["cfname"].ToString().Trim();
                        cmdWrite.Parameters["@last_name"].Value = reader["clname"].ToString().Trim();
                        cmdWrite.Parameters["@middle_initial"].Value = reader["cinitial"].ToString().Trim();
                        cmdWrite.Parameters["@employee_type"].Value = reader["cpaytype"].ToString().Trim();
                        cmdWrite.Parameters["@fed_id"].Value = reader["cfedid"].ToString().Trim();
                        cmdWrite.Parameters["@corp_name"].Value = reader["corp_name"].ToString().Trim();
                        cmdWrite.Parameters["@birth_date"].Value = Convert.ToDateTime(reader["dbirth"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        cmdWrite.Parameters["@address_1"].Value = reader["caddr1"].ToString().Trim(); ;
                        cmdWrite.Parameters["@address_2"].Value = reader["caddr2"].ToString().Trim(); ;
                        cmdWrite.Parameters["@city"].Value = reader["ccity"].ToString().Trim(); ;
                        cmdWrite.Parameters["@state"].Value = reader["cstate"].ToString().Trim(); ;
                        cmdWrite.Parameters["@zip"].Value = reader["czip"].ToString().Trim().PadRight(10).Substring(0, 5); ;
                        cmdWrite.Parameters["@phone"].Value = reader["cphone"].ToString().Trim(); ;
                        cmdWrite.Parameters["@gender"].Value = reader["csex"].ToString().Trim(); ;
                        cmdWrite.Parameters["@ethnicity"].Value = reader["cethniccd"].ToString().Trim(); ;
                        // if (ColumnExists(reader["""])
                        // cmdWrite.Parameters["@EEO1_class"].Value = reader["ceeoid"].ToString().Trim(); ;
                        try
                        {
                            cmdWrite.Parameters["@hire_date"].Value = Convert.ToDateTime(reader["dhire"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@hire_date"].Value = null;
                            System.Console.WriteLine("Hire Date format");
                        }
                        try
                        {
                            cmdWrite.Parameters["@rehire_date"].Value = Convert.ToDateTime(reader["drehired"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@rehire_date"].Value = null;
                            System.Console.WriteLine("Rehire Date format");
                        }
                        try
                        {
                            cmdWrite.Parameters["@service_date"].Value = Convert.ToDateTime(reader["dservice"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@service_date"].Value = null;
                            System.Console.WriteLine("Service Date format");
                        }
                        try
                        {
                            cmdWrite.Parameters["@term_date"].Value = Convert.ToDateTime(reader["dterminate"].ToString()).ToString("yyyy-MM-dd HH:mm:ss");
                        }
                        catch (Exception ex2)
                        {
                            cmdWrite.Parameters["@term_date"].Value = null;
                            System.Console.WriteLine("Term Date format");
                        }
                        cmdWrite.Parameters["@union_id"].Value = reader["cunionno"].ToString().Trim(); ;
                        cmdWrite.Parameters["@tax_state"].Value = reader["ctaxstate"].ToString().Trim(); ;
                        cmdWrite.Parameters["@eligible_for_rehire"].Value = reader["csutastate"].ToString().Trim(); ;
                        cmdWrite.Parameters["@marital_status"].Value = reader["cmarry"].ToString().Trim();
                        cmdWrite.Parameters["@num_allowances"].Value = reader["nfallow"];
                        cmdWrite.Parameters["@idEmployee"].Value = null; // reader[""];
                        cmdWrite.Parameters["@idProject_employee"].Value = null; // reader[""];
                        cmdWrite.Parameters["@ideor_employee"].Value = null; // reader[""];
                        cmdWrite.Parameters["@ideor_loan_out_corp"].Value = null; // reader[""];
                        cmdWrite.Parameters["@Deleted"].Value = 0;
                        cmdWrite.Parameters["@status"].Value = null;
                        cmdWrite.Parameters["@msg"].Value = null;
                        cmdWrite.Parameters["@update_count"].Value = 0;
                        cmdWrite.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                        cmdWrite.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                        cmdWrite.Parameters["@update_user"].Value = nCapsPayUserId;

                        //cmdWrite.Parameters["@update_datetime"].Value = null;
                        //cmdWrite.Parameters["@update_user"].Value = null;
                        // System.Console.WriteLine("{0}:{1}\n", reader["cempno"], reader["clname"]);
                        cmdWrite.ExecuteNonQuery();
                    }
                }
                reader.Close();
            }
            con.Close();
        }


        public DataTable CreateEmployeeList(int idEor, DataTable dtSSN)
        {
            String strEmployeeID = "SSN";
            if (dtSSN.Columns.Contains("EmployeeID"))
                strEmployeeID = "EmployeeID";
            DataTable dtEmployeeList = null ;
            if (dtSSN != null)
            {
                string strColumnName = String.Empty;
                if (dtSSN.Columns.Contains("SSN")) strColumnName = "SSN";
                else if (dtSSN.Columns.Contains("ssn")) strColumnName = "ssn";
                else if (dtSSN.Columns.Contains("Ssn")) strColumnName = "Ssn";
                else if (dtSSN.Columns.Contains("SSI")) strColumnName = "SSI";
                else if (dtSSN.Columns.Contains("ssi")) strColumnName = "ssi";
                else if (dtSSN.Columns.Contains("Ssi")) strColumnName = "Ssi";
                if (!strColumnName.Equals(String.Empty))
                {
                    for (int i = 0; i < dtSSN.Rows.Count; i++)
                    {
                        DataTable dtResult = this.GetEmployee(idEor, dtSSN.Rows[i][strColumnName].ToString(), dtSSN.Rows[i][strEmployeeID].ToString());
                        if (dtEmployeeList == null)
                            dtEmployeeList = dtResult.Copy();
                        else
                        {
                            try
                            {
                                dtEmployeeList.Merge(dtResult);
                            }
                            catch (Exception ex99)
                            {
                                System.Console.WriteLine(ex99.Message);
                            }
                        }
                    }
                }
            }
         //   System.Console.WriteLine("ee rows = {0}\n\n", dtEmployeeList.Rows.Count);
            return (dtEmployeeList);
        }



        public void CreateErrorOutputTable()
        {
            if (m_Errors == null)
            {
                m_Errors = new DataTable();
                if (!m_Errors.Columns.Contains("nbatchid")) m_Errors.Columns.Add("nbatchid", Type.GetType("System.Decimal"));
                if (!m_Errors.Columns.Contains("creference")) m_Errors.Columns.Add("creference", Type.GetType("System.String"));
                if (!m_Errors.Columns.Contains("cdescript")) m_Errors.Columns.Add("cdescript", Type.GetType("System.String"));
                if (!m_Errors.Columns.Contains("dadded_on")) m_Errors.Columns.Add("dadded_on", Type.GetType("System.String"));
                if (!m_Errors.Columns.Contains("id")) m_Errors.Columns.Add("id", Type.GetType("System.Int32"));
                if (!m_Errors.Columns.Contains("ctablename")) m_Errors.Columns.Add("ctablename", Type.GetType("System.String"));
                if (!m_Errors.Columns.Contains("csortorder")) m_Errors.Columns.Add("csortorder", Type.GetType("System.String"));
            }
        }




        public DataTable GetProjectsInTimecards()
        {
            DataTable dtDistinctProjects = new DataTable();
            DataView dvDistinctProjects = new DataView(m_TimeCards);
            dtDistinctProjects = dvDistinctProjects.ToTable(true, "idProject");
            for (int i = 0; i < dtDistinctProjects.Rows.Count; i++)
            {
                System.Console.WriteLine(dtDistinctProjects.Rows[i]["idProject"]);
            }
            return dtDistinctProjects;
        }


        public void CreateTimecardUploadByProjectId(object sender, EventArgs e)
        {
            int idInterface_batch = 0;
            m_TimeCards = m_InputTable.Copy();
            DataTable dtProjectList = GetProjectsInTimecards();
            for (int i = 0; i < dtProjectList.Rows.Count; i++)
            {
                System.Console.WriteLine(dtProjectList.Rows[i]["idProject"]);
                DataTable dtTimeCardsOneProject = new DataTable();
                dtTimeCardsOneProject = m_TimeCards.Copy();
                for (int j = 0; j < dtTimeCardsOneProject.Rows.Count; j++)
                {
                    if (!dtTimeCardsOneProject.Rows[j]["idProject"].Equals(dtProjectList.Rows[i]["idProject"]))
                    {
                        dtTimeCardsOneProject.Rows[j].Delete();
                    }
                }
                dtTimeCardsOneProject.AcceptChanges();
                m_InputTable = dtTimeCardsOneProject.Copy();
                CreateTimecardUpload(sender, e);
                try
                {
                    idInterface_batch = Convert.ToInt32(this.BatchId);
                    try
                    {
                        UpdateScaleRatesInStagingTables(idInterface_batch);
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine("Error caught in:  CreateTimecardUploadByProjectId({0})::UpdateScaleRatesInStagingTables;", this.BatchId);
                    }
                    CapsPayInvokeImporter();
                }
                catch
                {
                    System.Console.WriteLine("Error caught in:  CreateTimecardUploadByProjectId({0});", this.BatchId);
                }
            }
            return;
        }


        public void CreateTimecardUpload_Blueprint(object sender, EventArgs e)
        {
            /*
  
                  INSERT INTO [dbo].[vi_incoming_interface]
                           ([idIncoming_interface]
                           ,[description]
                           ,[sort_order]
                           ,[default_union_code]
                           ,[default_am_customer_num]
                           ,[default_file_location]
                           ,[default_timecard_file_format]
                           ,[default_employee_file_format]
                           ,[use_employee_home_location_for_work_location]
                           ,[default_work_location]
                           ,[default_prod_job_num])
                     VALUES
                           ('BLUEPRINT NYC'
                           ,'BLUEPRINT SPREADSHEET FORMAT'
                           ,'BLUEPRINT'
                           ,'NON'
                           ,'BLUP01'
                           ,''
                           ,'*.xlsx'
                           ,'*.csv'
                           ,0
                           ,''
                           ,'');

             Sub UpdateBeginningBalances()
                Dim strUserId As String, strServer As String, strPassword As String, strDatabase As String, strCon As String
                Dim strQuery As String, i As Long
                Dim nMininumRowLimitCheck As Integer
                Dim nDebit As Currency, nCredit As Currency, nAmount As Currency, nEEID As Integer
    
                Dim strGLAccount As String, strGLDescription, strYear As String, strPeriod As String, strUID As String
                Dim strSSN As String, strEEID As String, strExpenses As String
                Dim strLocation As String
                Dim STREARNINGSCODE As String
                Dim STRSTAFFTITLE As String
                Dim STRPAYRATE As String
                Dim STRSCALERATE As String
                Dim STRunits As String
                Dim strcostcode As String
                Dim strInterface_batch As String
                Dim strWorkState As String
                Dim strWorkStartDate As String
                Dim strWorkEndDate As String
    
                Dim con As ADODB.Connection
                Dim cmd As ADODB.Command
                Dim rs As ADODB.Recordset

                Set con = New ADODB.Connection
                Set cmd = New ADODB.Command
                Set rs = New ADODB.Recordset
    
                strUserId = "jndi1"
                strPassword = "c@ps2015"
    
   
    
    
    
                strServer = "EL-SQL-DEV-01\CAPSPAY"
                strDatabase = "caps_pay_payroll_DEV"

                strServer = "EL-SQL-QA-01\CAPSPAY"
                strDatabase = "caps_pay_payroll_TST"
    
                strServer = "EL-SQL-STG-01\CAPSPAY"
                strDatabase = "caps_pay_payroll_STG"

                strServer = "EL-DB-01\CAPSPAY"
                strDatabase = "caps_pay_payroll_PROD"
    
                    If Len(strDatabase) > 0 Then
        
                            strCon = "Provider=SQLOLEDB.1;Data Source=" & strServer & _
                                 ";Initial Catalog=" & strDatabase & _
                                 ";User ID=" & strUserId & ";Password=" & strPassword & ";"
        
                            con.ConnectionString = strCon
                            con.Open
                            If (con.State = ObjectStateEnum.adStateOpen) Then

                                i = 3
                                strSSN = "999999999"
                                Do While Len(Trim(strSSN)) > 0
                        
                                    strStaffId = Replace(CStr(Worksheets(1).Range("A" & CStr(i)).Value), "-", "")
                                    strStaffId = Trim(Left(Trim(strStaffId), 10))
                                    strEEID = "BP-" & Trim(strStaffId)
                                    strSSN = strEEID
                                    strQuery = "SELECT ssn FROM ideor_employee WHERE home_venue = '" & strStaffId & "'"
                        
                                    If Len(Trim(strStaffId)) = 0 Then
                                        Exit Do
                                    End If
                                    strLocation = CStr(Worksheets(1).Range("P" & CStr(i)).Value)
                                    If Left(strLocation, 1) = "9" Then
                                        strWorkState = "CA"
                                    Else
                                        strWorkState = "NY"
                                    End If
                                    STREARNINGSCODE = CStr(Worksheets(1).Range("H" & CStr(i)).Value)
                                    If STREARNINGSCODE = "Regular" Then
                                        STREARNINGSCODE = "10"
                                    Else
                                        If STREARNINGSCODE = "OT-Onsite" Then
                                            STREARNINGSCODE = "15"
                                        Else
                                            STREARNINGSCODE = "76"
                                        End If
                                    End If
                                    STRSTAFFTITLE = CStr(Worksheets(1).Range("D" & CStr(i)).Value)
                                    STRPAYRATE = CStr(Worksheets(1).Range("F" & CStr(i)).Value)
                                    STRSCALERATE = "1.0"
                                    strExpenses = CStr(Worksheets(1).Range("Q" & CStr(i)).Value)
                        
                                    STRunits = CStr(Worksheets(1).Range("K" & CStr(i)).Value)
                                    strcostcode = CStr(Worksheets(1).Range("N" & CStr(i)).Value)
                                    strInterface_batch = "14112"
                                    strWorkStartDate = CStr(Worksheets(1).Range("G" & CStr(i)).Value)
                                    strWorkEndDate = CStr(Worksheets(1).Range("G" & CStr(i)).Value)
                                    strQuery = "INSERT INTO vi_interface_timecard " & _
                                    " (idinterface_batch, work_state, work_zip, " & _
                                    " work_address_1, work_city, work_country, " & _
                                    " ssn, work_department, work_division, " & _
                                    " project_gl, job_gl, union_code, " & _
                                    " earnings_code, performance_type, contract_name, " & _
                                    " id_contract, worker_comp_type, paid_rate, " & _
                                    " work_start_date, work_end_date, " & _
                                    " scale_rate,  cost_code,  pay_period, " & _
                                    " work_units, Deleted, update_count, " & _
                                    " create_datetime, update_datetime, update_user, msg) " & _
                                    " VALUES ( " & _
                                    " " & strInterface_batch & ", '" & strWorkState & "', '" & strLocation & "', " & _
                                    " '', '', 'US', " & _
                                    " '" & strSSN & "', '', '', " & _
                                    " '', '', 'NON', " & _
                                    " '" & STREARNINGSCODE & "', '" & Left(STRSTAFFTITLE, 20) & "', 'NON - BLUEPRINT', " & _
                                    " 2114, 'CREW', " & STRPAYRATE & ", " & _
                                    " '" & strWorkStartDate & "', '" & strWorkEndDate & "', " & _
                                    " " & STRSCALERATE & ", '" & strcostcode & "', 'BW', " & _
                                    " " & STRunits & ", 0, 0, " & _
                                    " '2016-01-29 23:54:00', '2016-01-19 23:54:00', 707, '" & STRSTAFFTITLE & "') "
                        
                                    Debug.Print strQuery
          
                        

                                
                                
                                
                                    cmd.ActiveConnection = con
                                    cmd.CommandText = strQuery
                                    cmd.CommandType = adCmdText
                                    cmd.Execute
                        
                                    i = i + 1
                        
                                Loop
                            End If
                            con.Close
                    End If
    
                'con.Close
                Set con = Nothing
                Set cmd = Nothing
            End Sub
            */
            //            if (rbtnEmployees.Checked.Equals(true))
            //            {
            //                this.PostEmployeesToCapsPay();
            //            }
            //            else
            //            {
            // System.Data.SqlClient.SqlParameter p = new System.Data.SqlClient.SqlParameter();
            String strScaleRate = String.Empty;
            Decimal nFlatRate = 0, nHourlyRate = 0, nUnits = 0;
            String strBatchId = CreateCapsPayBatchHeaderRecord("Timecard Upload (Blueprint)");
            DateTime dWorkStart = DateTime.Parse("1900-01-01");
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
            if (this.WriteServer.Trim().Length == 0)
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
            }
            else
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
            }

            WriteConnection.Open();

            if (WriteConnection.State == ConnectionState.Open)
            {
                // System.Console.WriteLine("connection open\n");
                if (InputTable.Rows.Count > 0)
                {
                    System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                    cmd.Connection = WriteConnection;
                    if (this.SchemaFormat.Equals("idColumnName"))
                    {
                        cmd.CommandText = "INSERT INTO vi_interface_timecard (idInterface_batch, " +
                        "idclient_prod_job_num, work_city, work_state, work_zip, work_country, work_start_date, " +
                        "ssn, work_department, work_division, project_gl, job_gl, " +
                        "union_code, earnings_code, performance_type, contract_name, " +
                        "worker_comp_type, paid_rate, scale_rate, cost_code, pay_period, " +
                        "work_units, num_100_hrs, num_150_hrs, num_200_hrs, num_oth_hrs, " +
                        "oth_multiplier, create_datetime, update_datetime, update_user, id_contract, msg) " +
                        "VALUES (@idInterface_batch, " +
                        "@idclient_prod_job_num, @work_city, @work_state, @work_zip, @work_country, @work_start_date, " +
                        "@ssn, @work_department, @work_division, @project_gl, @job_gl, " +
                        "@union_code, @earnings_code, @performance_type, @contract_name, " +
                        "@worker_comp_type, @paid_rate, @scale_rate, @cost_code, @pay_period, " +
                        "@work_units, @num_100_hrs, @num_150_hrs, @num_200_hrs, @num_oth_hrs, " +
                        "@oth_multiplier, @create_datetime, @update_datetime, @update_user, @id_contract, @msg) ";
                    }
                    else
                    {
                        cmd.CommandText = "INSERT INTO CapsPay.vi_interface_timecard (Interface_Batch_Id, " +
                        "client_prod_job_num, work_city, work_state, work_zip, work_country, work_start_date, " +
                        "ssn, work_department, work_division, project_gl, job_gl, " +
                        "union_code, earnings_code, performance_type, contract_name, " +
                        "worker_comp_type, paid_rate, scale_rate, cost_code, pay_period, " +
                        "work_units, num_100_hrs, num_150_hrs, num_200_hrs, num_oth_hrs, " +
                        "oth_multiplier, created_on, updated_on, updated_by, contract_id, msg, Alternate_Employee_ID) " +
                        "VALUES (@idInterface_batch, " +
                        "@idclient_prod_job_num, @work_city, @work_state, @work_zip, @work_country, @work_start_date, " +
                        "@ssn, @work_department, @work_division, @project_gl, @job_gl, " +
                        "@union_code, @earnings_code, @performance_type, @contract_name, " +
                        "@worker_comp_type, @paid_rate, @scale_rate, @cost_code, @pay_period, " +
                        "@work_units, @num_100_hrs, @num_150_hrs, @num_200_hrs, @num_oth_hrs, " +
                        "@oth_multiplier, @create_datetime, @update_datetime, @update_user, @id_contract, @msg, @Alternate_Employee_ID) ";
                    }

                    cmd.Parameters.Add("@idInterface_batch", System.Data.SqlDbType.BigInt);
                    cmd.Parameters.Add("@idclient_prod_job_num", System.Data.SqlDbType.BigInt);
                    cmd.Parameters.Add("@work_city", System.Data.SqlDbType.VarChar, 30);
                    cmd.Parameters.Add("@work_state", System.Data.SqlDbType.VarChar, 2);
                    cmd.Parameters.Add("@work_zip", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@work_country", System.Data.SqlDbType.VarChar, 3);
                    cmd.Parameters.Add("@work_start_date", System.Data.SqlDbType.DateTime);
                    // cmd.Parameters.Add("@work_end_date", System.Data.SqlDbType.DateTime);
                    cmd.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar, 11);
                    cmd.Parameters.Add("@Alternate_Employee_ID", System.Data.SqlDbType.VarChar, 20);
                    cmd.Parameters.Add("@work_department", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@work_division", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@project_gl", System.Data.SqlDbType.VarChar, 12);
                    cmd.Parameters.Add("@job_gl", System.Data.SqlDbType.VarChar, 12);
                    cmd.Parameters.Add("@union_code", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@earnings_code", System.Data.SqlDbType.VarChar, 40);
                    cmd.Parameters.Add("@performance_type", System.Data.SqlDbType.VarChar, 20);
                    cmd.Parameters.Add("@contract_name", System.Data.SqlDbType.VarChar, 128);
                    cmd.Parameters.Add("@worker_comp_type", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@paid_rate", System.Data.SqlDbType.Decimal, 16);
                    cmd.Parameters["@paid_rate"].Precision = 16;
                    cmd.Parameters["@paid_rate"].Scale = 4;
                    cmd.Parameters.Add("@scale_rate", System.Data.SqlDbType.Decimal, 16);
                    cmd.Parameters["@scale_rate"].Precision = 16;
                    cmd.Parameters["@scale_rate"].Scale = 4;

                    cmd.Parameters.Add("@cost_code", System.Data.SqlDbType.VarChar, 20);
                    cmd.Parameters.Add("@pay_period", System.Data.SqlDbType.VarChar, 2);

                    cmd.Parameters.Add("@work_units", System.Data.SqlDbType.Decimal, 16);
                    cmd.Parameters["@work_units"].Precision = 16;
                    cmd.Parameters["@work_units"].Scale = 4;

                    cmd.Parameters.Add("@num_100_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_100_hrs"].Precision = 5;
                    cmd.Parameters["@num_100_hrs"].Scale = 2;

                    cmd.Parameters.Add("@num_150_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_150_hrs"].Precision = 5;
                    cmd.Parameters["@num_150_hrs"].Scale = 2;

                    cmd.Parameters.Add("@num_200_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_200_hrs"].Precision = 5;
                    cmd.Parameters["@num_200_hrs"].Scale = 2;

                    cmd.Parameters.Add("@num_oth_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_oth_hrs"].Precision = 5;
                    cmd.Parameters["@num_oth_hrs"].Scale = 2;

                    cmd.Parameters.Add("@oth_multiplier", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@oth_multiplier"].Precision = 5;
                    cmd.Parameters["@oth_multiplier"].Scale = 2;

                    cmd.Parameters.Add("@create_datetime", System.Data.SqlDbType.DateTime);
                    cmd.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime);
                    cmd.Parameters.Add("@update_user", System.Data.SqlDbType.Int);
                    cmd.Parameters.Add("@id_contract", System.Data.SqlDbType.BigInt);
                    cmd.Parameters.Add("@msg", System.Data.SqlDbType.VarChar, 255);
                    cmd.Prepare();
                    for (int i = 0; i < InputTable.Rows.Count; i++)
                    {
                        cmd.Parameters["@idInterface_batch"].Value = this.BatchId;
                        if (InputTable.Columns.Contains("idclient_prod_job_num"))
                        {
                            if (InputTable.Rows[i]["idclient_prod_job_num"] == DBNull.Value)
                                cmd.Parameters["@idclient_prod_job_num"].Value = DBNull.Value;
                            else if (InputTable.Rows[i]["idclient_prod_job_num"].ToString().Equals("0"))
                                cmd.Parameters["@idclient_prod_job_num"].Value = DBNull.Value;
                            else
                                cmd.Parameters["@idclient_prod_job_num"].Value = InputTable.Rows[i]["idclient_prod_job_num"].ToString();
                        }
                        else
                            cmd.Parameters["@idclient_prod_job_num"].Value = DBNull.Value;




                        cmd.Parameters["@work_city"].Value = "";
                        cmd.Parameters["@work_state"].Value = "";
                        // cmd.Parameters["@work_state"].Value = this.ProjectLocation;
                        cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["Location"].ToString().Trim();
                        cmd.Parameters["@work_country"].Value = "";
                        if (InputTable.Columns.Contains("x_Date_Worked"))
                            dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["x_Date_Worked"].ToString());
                        else if (InputTable.Columns.Contains("date"))
                            dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["date"].ToString());
                        else if (InputTable.Columns.Contains("work_start_date"))
                            dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["work_start_date"].ToString());

                        cmd.Parameters["@work_start_date"].Value = dWorkStart.ToString("yyyy-MM-dd HH:mm:ss");
                       // cmd.Parameters["@work_end_date"].Value = dWorkStart.ToString("yyyy-MM-dd HH:mm:ss");

                        cmd.Parameters["@ssn"].Value = "BP-" + InputTable.Rows[i]["x_Staff_ID"].ToString().Replace("-", "").Trim();
                        cmd.Parameters["@Alternate_Employee_ID"].Value = "" + InputTable.Rows[i]["x_Staff_ID"].ToString().Trim();

                        if (InputTable.Columns.Contains("Emp Dept"))
                            cmd.Parameters["@work_department"].Value = InputTable.Rows[i]["Emp Dept"].ToString().Trim();
                        else if (InputTable.Columns.Contains("dept"))
                            cmd.Parameters["@work_department"].Value = InputTable.Rows[i]["dept"].ToString().Trim();
                        else if (InputTable.Columns.Contains("work_department"))
                            cmd.Parameters["@work_department"].Value = InputTable.Rows[i]["work_department"].ToString().Trim();
                        else
                            cmd.Parameters["@work_department"].Value = "";

                        if (InputTable.Columns.Contains("Emp Dept"))
                            cmd.Parameters["@work_division"].Value = InputTable.Rows[i]["Emp Dept"].ToString().Trim();
                        else if (InputTable.Columns.Contains("div"))
                            cmd.Parameters["@work_division"].Value = InputTable.Rows[i]["div"].ToString().Trim();
                        else if (InputTable.Columns.Contains("work_division"))
                            cmd.Parameters["@work_division"].Value = InputTable.Rows[i]["work_division"].ToString().Trim();
                        else
                            cmd.Parameters["@work_division"].Value = "";

                        if (InputTable.Columns.Contains("PRGL Job Code"))
                            cmd.Parameters["@project_gl"].Value = InputTable.Rows[i]["PRGL Job Code"].ToString().Trim();
                        else if (InputTable.Columns.Contains("project_gl"))
                            cmd.Parameters["@project_gl"].Value = InputTable.Rows[i]["project_gl"].ToString().Trim();
                        else if (InputTable.Columns.Contains("project"))
                            cmd.Parameters["@project_gl"].Value = InputTable.Rows[i]["project"].ToString().Trim();
                        else
                            cmd.Parameters["@project_gl"].Value = "";

                        if (InputTable.Columns.Contains("Event Code"))
                            cmd.Parameters["@job_gl"].Value = InputTable.Rows[i]["Event Code"].ToString().Trim();
                        else if (InputTable.Columns.Contains("job_gl"))
                            cmd.Parameters["@job_gl"].Value = InputTable.Rows[i]["job_gl"].ToString().Trim();
                        else if (InputTable.Columns.Contains("job"))
                            cmd.Parameters["@job_gl"].Value = InputTable.Rows[i]["job"].ToString().Trim();
                        else
                            cmd.Parameters["@job_gl"].Value = "";

                        String strUnionField = String.Empty;
                        if (InputTable.Columns.Contains("union"))
                            strUnionField = "union";
                        else if (InputTable.Columns.Contains("union_code"))
                            strUnionField = "union_code";
                        else if (InputTable.Columns.Contains("union_id"))
                            strUnionField = "union_id";
                        else
                            strUnionField = "cunionno";
                        if (InputTable.Columns.Contains(strUnionField))
                        {
                            if (InputTable.Rows[i][strUnionField].ToString().Trim().Length == 0) cmd.Parameters["@union_code"].Value = "NON";
                            else cmd.Parameters["@union_code"].Value = InputTable.Rows[i][strUnionField].ToString().Trim();
                        }
                        else 
                            cmd.Parameters["@union_code"].Value = "NON";

                        if (InputTable.Columns.Contains("Pay Code"))
                            cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["Pay Code"].ToString().Trim();
                        else if (InputTable.Columns.Contains("earnings_code"))
                            cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["earnings_code"].ToString().Trim();
                        else if (InputTable.Columns.Contains("x_Work_Type"))
                        {
                            if (InputTable.Rows[i]["x_Work_Type"].ToString().Trim().Equals("Regular", StringComparison.InvariantCultureIgnoreCase))
                                cmd.Parameters["@earnings_code"].Value = "10";
                            else if (InputTable.Rows[i]["x_Work_Type"].ToString().Trim().Equals("OT-Onsite", StringComparison.InvariantCultureIgnoreCase))
                                cmd.Parameters["@earnings_code"].Value = "15";
                            else
                                cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["x_Work_Type"].ToString().Trim();
                        }
                        else 
                            cmd.Parameters["@earnings_code"].Value = "10";

                        if (InputTable.Columns.Contains("x_Staff_Title"))
                        {
                            cmd.Parameters["@performance_type"].Value = InputTable.Rows[i]["x_Staff_Title"].ToString().Trim();
                            cmd.Parameters["@msg"].Value = InputTable.Rows[i]["x_Staff_Title"].ToString().Trim();
                        }
                        else
                        {
                            cmd.Parameters["@performance_type"].Value = InputTable.Rows[i]["cperftype"].ToString().Trim();
                            cmd.Parameters["@msg"].Value = DBNull.Value;
                        }

                        if (InputTable.Columns.Contains("contract_name"))
                            cmd.Parameters["@contract_name"].Value = InputTable.Rows[i]["contract_name"].ToString().Trim();
                        else if (InputTable.Columns.Contains("conttype"))
                            cmd.Parameters["@contract_name"].Value = InputTable.Rows[i]["conttype"].ToString().Trim();
                        else
                            cmd.Parameters["@contract_name"].Value = this.ContractName;

                        if (InputTable.Columns.Contains("worker_comp_type"))
                            cmd.Parameters["@worker_comp_type"].Value = InputTable.Rows[i]["worker_comp_type"].ToString().Trim();
                        else if (InputTable.Columns.Contains("cwccode"))
                            cmd.Parameters["@worker_comp_type"].Value = InputTable.Rows[i]["cwccode"].ToString().Trim();
                        else
                            cmd.Parameters["@worker_comp_type"].Value = "CREW";

                        if (InputTable.Columns.Contains("amount"))
                        {
                            if (InputTable.Rows[i]["amount"].ToString().Trim().Length == 0)
                                nFlatRate = 0;
                            else
                                nFlatRate = Convert.ToDecimal(InputTable.Rows[i]["amount"].ToString().Replace("$", "").Trim());
                        }
                        if (InputTable.Columns.Contains("x_Staff_Rate"))
                        {
                            if (InputTable.Rows[i]["x_Staff_Rate"].ToString().Replace("$", "").Trim().Length == 0)
                                nHourlyRate = 0;
                            else
                                nHourlyRate = Convert.ToDecimal(InputTable.Rows[i]["x_Staff_Rate"].ToString().Replace("$", "").Trim());
                        }
                        else if (InputTable.Columns.Contains("nrate"))
                        {
                            if (InputTable.Rows[i]["nrate"].ToString().Replace("$", "").Trim().Length == 0)
                                nHourlyRate = 0;
                            else
                                nHourlyRate = Convert.ToDecimal(InputTable.Rows[i]["nrate"].ToString().Replace("$", "").Trim());
                        }
                        else if (InputTable.Columns.Contains("hourly_rate"))
                        {
                            if (InputTable.Rows[i]["hourly_rate"].ToString().Replace("$", "").Trim().Length == 0)
                                nHourlyRate = 0;
                            else
                            {
                                String strHourlyRate = InputTable.Rows[i]["hourly_rate"].ToString().Replace("$", "").Trim();
                                strHourlyRate = strHourlyRate.Replace("..", ".");
                                nHourlyRate = Convert.ToDecimal(strHourlyRate);
                            }
                        }


                        cmd.Parameters["@paid_rate"].Value = (nFlatRate == 0) ? nHourlyRate : nFlatRate;


                        if (InputTable.Columns.Contains("x_Hours_Actual"))
                        {
                            try
                            {
                                cmd.Parameters["@work_units"].Value = Convert.ToDecimal(InputTable.Rows[i]["x_Hours_Actual"]);
                            }
                            catch (Exception ex99)
                            {
                                System.Console.WriteLine("{0}", InputTable.Rows[i]["hours"]);
                                System.Console.WriteLine("{0}", ex99.Message);
                                System.Console.WriteLine("{0}", ex99.Source);
                                System.Console.WriteLine("{0}", ex99.StackTrace);
                                cmd.Parameters["@work_units"].Value = 1;
                            }
                        }
                        else if (InputTable.Columns.Contains("nunits"))
                        {
                            try
                            {
                                cmd.Parameters["@work_units"].Value = Convert.ToDecimal(InputTable.Rows[i]["nunits"]);
                            }
                            catch (Exception ex99)
                            {
                                System.Console.WriteLine("{0}", ex99.Message);
                                System.Console.WriteLine("{0}", ex99.Source);
                                System.Console.WriteLine("{0}", ex99.StackTrace);
                                cmd.Parameters["@work_units"].Value = 0;
                            }
                        }
                        else if (InputTable.Columns.Contains("straight_time_hours"))
                        {
                            try
                            {
                                cmd.Parameters["@work_units"].Value = Convert.ToDecimal(InputTable.Rows[i]["straight_time_hours"]);
                            }
                            catch (Exception ex99)
                            {
                                System.Console.WriteLine("{0}", ex99.Message);
                                System.Console.WriteLine("{0}", ex99.Source);
                                System.Console.WriteLine("{0}", ex99.StackTrace);
                                cmd.Parameters["@work_units"].Value = 0;
                            }
                        }

                        if (InputTable.Columns.Contains("x_Work_Type"))
                        {
                            if (InputTable.Rows[i]["x_Work_Type"].ToString().Trim().Equals("Regular"))
                            {
                                strScaleRate = "1.0";
                                cmd.Parameters["@scale_rate"].Value = 1.0;
                            }
                            else if (InputTable.Rows[i]["x_Work_Type"].ToString().Trim().Equals("OT-Onsite"))
                            {
                                strScaleRate = "1.0";
                                cmd.Parameters["@scale_rate"].Value = 1.0;
                            }
                            else
                                strScaleRate = "1.0";
                        }
                        else
                        {
                            if (InputTable.Columns.Contains("scale_rate"))
                            {
                                try
                                {
                                    cmd.Parameters["@scale_rate"].Value = Convert.ToDecimal(InputTable.Rows[i]["scale_rate"]);
                                    strScaleRate = InputTable.Rows[i]["scale_rate"].ToString().Trim();
                                    strScaleRate = "1.0";
                                }
                                catch (Exception ex99)
                                {
                                    System.Console.WriteLine("{0}", ex99.Message);
                                    System.Console.WriteLine("{0}", ex99.Source);
                                    System.Console.WriteLine("{0}", ex99.StackTrace);
                                    cmd.Parameters["@scale_rate"].Value = 0;
                                }
                            }
                            else
                            {
                                try
                                {
                                    cmd.Parameters["@scale_rate"].Value = Convert.ToDecimal(InputTable.Rows[i]["nscale"]);
                                }
                                catch (Exception ex99)
                                {
                                    System.Console.WriteLine("{0}", ex99.Message);
                                    System.Console.WriteLine("{0}", ex99.Source);
                                    System.Console.WriteLine("{0}", ex99.StackTrace);
                                    cmd.Parameters["@scale_rate"].Value = 1.0;
                                }
                            }
                        }
                        if (InputTable.Columns.Contains("x_Job_Number"))
                            cmd.Parameters["@cost_code"].Value = InputTable.Rows[i]["x_Job_Number"].ToString().Trim();
                        else if (InputTable.Columns.Contains("costcode"))
                            cmd.Parameters["@cost_code"].Value = InputTable.Rows[i]["costcode"].ToString().Trim();
                        else if (InputTable.Columns.Contains("cost_code"))
                            cmd.Parameters["@cost_code"].Value = InputTable.Rows[i]["cost_code"].ToString().Trim();
                        else
                            cmd.Parameters["@cost_code"].Value = "";


                        if (InputTable.Columns.Contains("pay_period"))
                        {
                            if (String.IsNullOrEmpty(InputTable.Rows[i]["pay_period"].ToString().Trim()))
                                cmd.Parameters["@pay_period"].Value = this.PayPeriod;
                            else
                                cmd.Parameters["@pay_period"].Value = InputTable.Rows[i]["pay_period"].ToString().Trim();
                        }
                        else if (InputTable.Columns.Contains("cpayperiod"))
                        {
                            if (String.IsNullOrEmpty(InputTable.Rows[i]["cpayperiod"].ToString().Trim()))
                                cmd.Parameters["@pay_period"].Value = this.PayPeriod;
                            else
                                cmd.Parameters["@pay_period"].Value = InputTable.Rows[i]["cpayperiod"].ToString().Trim();
                        }
                        else
                            cmd.Parameters["@pay_period"].Value = "BW";

                        String strUnitsField = InputTable.Columns.Contains("x_Hours_Actual") ? "x_Hours_Actual" : InputTable.Columns.Contains("nunits") ? "nunits" : InputTable.Columns.Contains("hours") ? "hours" : InputTable.Columns.Contains("straight_time_hours") ? "straight_time_hours" : "total_hours";
                        Decimal nUnitsValue = 0L;
                        try
                        {
                            nUnitsValue = Convert.ToDecimal(InputTable.Rows[i][strUnitsField]);
                        }
                        catch (Exception ex99)
                        {
                            System.Console.WriteLine("{0}", ex99.Message);
                            System.Console.WriteLine("{0}", ex99.Source);
                            System.Console.WriteLine("{0}", ex99.StackTrace);
                            nUnitsValue = 0L;
                        }
                        switch (strScaleRate)
                        {
                            case "1":
                            case "1.0":
                                cmd.Parameters["@num_100_hrs"].Value = nUnitsValue; // Convert.ToDecimal( InputTable.Rows[i][strUnitsField]);
                                cmd.Parameters["@num_150_hrs"].Value = "0";
                                cmd.Parameters["@num_200_hrs"].Value = "0";
                                cmd.Parameters["@num_oth_hrs"].Value = "0";
                                cmd.Parameters["@oth_multiplier"].Value = "0";
                                break;
                            case "1.5":
                                cmd.Parameters["@num_100_hrs"].Value = "0";
                                cmd.Parameters["@num_150_hrs"].Value = nUnitsValue; // Convert.ToDecimal( InputTable.Rows[i][strUnitsField]);
                                cmd.Parameters["@num_200_hrs"].Value = "0";
                                cmd.Parameters["@num_oth_hrs"].Value = "0";
                                cmd.Parameters["@oth_multiplier"].Value = "0";
                                break;
                            case "2":
                                cmd.Parameters["@num_100_hrs"].Value = "0";
                                cmd.Parameters["@num_150_hrs"].Value = "0";
                                cmd.Parameters["@num_200_hrs"].Value = nUnitsValue; // Convert.ToDecimal( InputTable.Rows[i][strUnitsField]);
                                cmd.Parameters["@num_oth_hrs"].Value = "0";
                                cmd.Parameters["@oth_multiplier"].Value = "0";
                                break;
                            default:
                                cmd.Parameters["@num_100_hrs"].Value = "0";
                                cmd.Parameters["@num_150_hrs"].Value = "0";
                                cmd.Parameters["@num_200_hrs"].Value = "0";
                                cmd.Parameters["@num_oth_hrs"].Value = nUnitsValue; // Convert.ToDecimal( InputTable.Rows[i][strUnitsField]);
                                if (InputTable.Columns.Contains("scale_rate"))
                                {
                                    try
                                    {
                                        cmd.Parameters["@oth_multiplier"].Value = Convert.ToDecimal(InputTable.Rows[i]["scale_rate"]);
                                    }
                                    catch (Exception ex99)
                                    {
                                        System.Console.WriteLine("{0}", ex99.Message);
                                        System.Console.WriteLine("{0}", ex99.Source);
                                        System.Console.WriteLine("{0}", ex99.StackTrace);
                                        cmd.Parameters["@oth_multiplier"].Value = 0L;
                                    }

                                }
                                else
                                {
                                    cmd.Parameters["@oth_multiplier"].Value = 0L;
                                }
                                break;
                        }
                        cmd.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                        cmd.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                        cmd.Parameters["@update_user"].Value = nCapsPayUserId;
                        if (InputTable.Columns.Contains("idContract"))
                            cmd.Parameters["@id_contract"].Value = InputTable.Rows[i]["idContract"].ToString().Trim();
                        else if (InputTable.Columns.Contains("Contract_Id"))
                            cmd.Parameters["@id_contract"].Value = InputTable.Rows[i]["Contract_Id"].ToString().Trim();
                        else
                            cmd.Parameters["@id_contract"].Value = this.ContractId;
                        cmd.Prepare();
                        //System.Console.WriteLine(cmd.CommandText);
                        for (int j = 0; j < cmd.Parameters.Count; j++)
                        {
                            System.Console.WriteLine("[{0}]:[{1}]:[{2}]", j, cmd.Parameters[j].ParameterName, cmd.Parameters[j].Value);
                        }
                        System.Console.WriteLine("\n\n\n\n\n\n\n\n\n\n\n\n\n");
                        // 2015-06-24 generating an error on wbhub uploads
                        try
                        {
                            cmd.ExecuteNonQuery();
                        }
                        catch (Exception ex99)
                        {
                            System.Console.WriteLine("\n\n\n\n\n\n Exception in -> CreateTimeCardUpload::cmd.ExecuteNonQuery()");
                            System.Console.WriteLine(ex99.Source);
                            System.Console.WriteLine(ex99.Message);
                            System.Console.WriteLine(ex99.StackTrace);
                        }
                    }

                    if (this.SchemaFormat.Equals("Column_Name_Id"))
                    {
                        String strCommandText = appSettings.UpdateSSNUsingHomeVenue.Replace("{idInterface_batch}", this.BatchId);
                        strCommandText = strCommandText.Replace("from vi_interface_timecard", "from CapsPay.vi_interface_timecard");
                        strCommandText = strCommandText.Replace("join eo_eor_employee", "join CapsPay.eo_eor_employee_master");
                        strCommandText = strCommandText.Replace(".idInterface_batch", ".Interface_Batch_Id");
                        cmd.CommandText = strCommandText;
                    }
                    else
                    {
                        cmd.CommandText = appSettings.UpdateSSNUsingHomeVenue.Replace("{idInterface_batch}", this.BatchId);
                    }

                    System.Console.WriteLine("\n\n\n");
                    System.Console.WriteLine(cmd.CommandText);
                    cmd.ExecuteNonQuery();
                    
                    if (this.SchemaFormat.Equals("Column_Name_Id"))
                    {
                        String strCommandText = appSettings.UpdatePerformanceTypes.Replace("{idInterface_batch}", this.BatchId);
                        strCommandText = strCommandText.Replace("from vi_interface_timecard", "from CapsPay.vi_interface_timecard");
                        strCommandText = strCommandText.Replace("join vwIF_GetOccupationList", "join CapsPay.vwIF_GetOccupationList");
                        strCommandText = strCommandText.Replace(".idInterface_batch", ".Interface_Batch_Id");
                        strCommandText = strCommandText.Replace(".id_contract", ".Contract_Id");
                        strCommandText = strCommandText.Replace(".idContract", ".Contract_Id");
                        cmd.CommandText = strCommandText;
                    }
                    else
                    {
                        cmd.CommandText = appSettings.UpdatePerformanceTypes.Replace("{idInterface_batch}", this.BatchId);
                    }
                    System.Console.WriteLine("\n\n\n");
                    System.Console.WriteLine(cmd.CommandText);
                    cmd.ExecuteNonQuery();
                    
                    if (this.SchemaFormat.Equals("Column_Name_Id"))
                    {
                        String strCommandText = appSettings.UpdateWorkStatesUsingZipCode.Replace("{idInterface_batch}", this.BatchId);
                        strCommandText = strCommandText.Replace("from vi_interface_timecard", "from CapsPay.vi_interface_timecard");
                        strCommandText = strCommandText.Replace("join vi_interface_batch", "join CapsPay.vi_interface_batch");
                        strCommandText = strCommandText.Replace("join cl_project_location", "join CapsPay.cl_project_location");
                        strCommandText = strCommandText.Replace(".idInterface_batch", ".Interface_Batch_Id");
                        strCommandText = strCommandText.Replace(".idProject", ".Project_Id");
                        strCommandText = strCommandText.Replace(".idproject", ".Project_Id");
                        strCommandText = strCommandText.Replace(".id_project", ".Project_Id");
                        cmd.CommandText = strCommandText;
                    }
                    else
                    {
                        cmd.CommandText = appSettings.UpdateWorkStatesUsingZipCode.Replace("{idInterface_batch}", this.BatchId);
                    }
                    System.Console.WriteLine("\n\n\n");
                    System.Console.WriteLine(cmd.CommandText);
                    cmd.ExecuteNonQuery();
                    cmd.Dispose();
                }
            }
            /*
              
              
              
              
             */

            WriteConnection.Close();
            WriteConnection.Dispose();
       }





        public void CreateTimecardUpload(object sender, EventArgs e)
        {
//            if (rbtnEmployees.Checked.Equals(true))
//            {
//                this.PostEmployeesToCapsPay();
//            }
//            else
//            {
            // System.Data.SqlClient.SqlParameter p = new System.Data.SqlClient.SqlParameter();
            String strScaleRate = String.Empty;
                Decimal nFlatRate = 0, nHourlyRate = 0, nUnits = 0;
                String strBatchId = CreateCapsPayBatchHeaderRecord("Timecard Upload");
                DateTime dWorkStart = DateTime.Parse("1900-01-01");
                int nCapsPayUserId = GetCapsPayUserId();
                CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
                System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
                if (this.WriteServer.Trim().Length == 0)
                {
                    WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
                }
                else
                {
                    WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
                }

                WriteConnection.Open();

                if (WriteConnection.State == ConnectionState.Open)
                {
                    // System.Console.WriteLine("connection open\n");
                    if (InputTable.Rows.Count > 0)
                    {
                       System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                        cmd.Connection = WriteConnection;
                        if (this.SchemaFormat.Equals("idColumnName"))
                        {
                            cmd.CommandText = "INSERT INTO vi_interface_timecard (idInterface_batch, " +
                            "idclient_prod_job_num, work_city, work_state, work_zip, work_country, work_start_date, " +
                            "ssn, work_department, work_division, project_gl, job_gl, " +
                            "union_code, earnings_code, performance_type, contract_name, " +
                            "worker_comp_type, paid_rate, scale_rate, cost_code, pay_period, " +
                            "work_units, num_100_hrs, num_150_hrs, num_200_hrs, num_oth_hrs, " +
                            "oth_multiplier, create_datetime, update_datetime, update_user, id_contract, update_count, Deleted) " +
                            "VALUES (@idInterface_batch, " +
                            "@idclient_prod_job_num, @work_city, @work_state, @work_zip, @work_country, @work_start_date, " +
                            "@ssn, @work_department, @work_division, @project_gl, @job_gl, " +
                            "@union_code, @earnings_code, @performance_type, @contract_name, " +
                            "@worker_comp_type, @paid_rate, @scale_rate, @cost_code, @pay_period, " +
                            "@work_units, @num_100_hrs, @num_150_hrs, @num_200_hrs, @num_oth_hrs, " +
                            "@oth_multiplier, @create_datetime, @update_datetime, @update_user, @id_contract, @update_count, @is_Deleted) ";
                        }
                        else
                        {
                            cmd.CommandText = "INSERT INTO CapsPay.vi_interface_timecard (Interface_Batch_Id, " +
                            "client_prod_job_num, work_city, work_state, work_zip, work_country, work_start_date, " +
                            "ssn, work_department, work_division, project_gl, job_gl, " +
                            "union_code, earnings_code, performance_type, contract_name, " +
                            "worker_comp_type, paid_rate, scale_rate, cost_code, pay_period, " +
                            "work_units, num_100_hrs, num_150_hrs, num_200_hrs, num_oth_hrs, " +
                            "oth_multiplier, created_on, updated_on, updated_by, contract_id, Update_Count, Is_Deleted, Alternate_Employee_ID) " +
                            "VALUES (@idInterface_batch, " +
                            "@idclient_prod_job_num, @work_city, @work_state, @work_zip, @work_country, @work_start_date, " +
                            "@ssn, @work_department, @work_division, @project_gl, @job_gl, " +
                            "@union_code, @earnings_code, @performance_type, @contract_name, " +
                            "@worker_comp_type, @paid_rate, @scale_rate, @cost_code, @pay_period, " +
                            "@work_units, @num_100_hrs, @num_150_hrs, @num_200_hrs, @num_oth_hrs, " +
                            "@oth_multiplier, @create_datetime, @update_datetime, @update_user, @id_contract, @update_count, @is_Deleted, @Alternate_Employee_ID) ";
                        }
                        cmd.Parameters.Add("@idInterface_batch", System.Data.SqlDbType.BigInt);
                        cmd.Parameters.Add("@idclient_prod_job_num", System.Data.SqlDbType.BigInt);
                        cmd.Parameters.Add("@work_city", System.Data.SqlDbType.VarChar, 30);
                        cmd.Parameters.Add("@work_state", System.Data.SqlDbType.VarChar, 2);
                        cmd.Parameters.Add("@work_zip", System.Data.SqlDbType.VarChar, 10);
                        cmd.Parameters.Add("@work_country", System.Data.SqlDbType.VarChar, 3);
                        cmd.Parameters.Add("@work_start_date", System.Data.SqlDbType.DateTime);
                        cmd.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar, 11);
                        cmd.Parameters.Add("@Alternate_Employee_ID", System.Data.SqlDbType.VarChar, 20);
                        cmd.Parameters.Add("@work_department", System.Data.SqlDbType.VarChar, 10);
                        cmd.Parameters.Add("@work_division", System.Data.SqlDbType.VarChar, 10);
                        cmd.Parameters.Add("@project_gl", System.Data.SqlDbType.VarChar, 12);
                        cmd.Parameters.Add("@job_gl", System.Data.SqlDbType.VarChar, 12);
                        cmd.Parameters.Add("@union_code", System.Data.SqlDbType.VarChar, 10);
                        cmd.Parameters.Add("@earnings_code", System.Data.SqlDbType.VarChar, 40);
                        cmd.Parameters.Add("@performance_type", System.Data.SqlDbType.VarChar, 20);
                        cmd.Parameters.Add("@contract_name", System.Data.SqlDbType.VarChar, 128);
                        cmd.Parameters.Add("@worker_comp_type", System.Data.SqlDbType.VarChar, 10);
                        cmd.Parameters.Add("@paid_rate", System.Data.SqlDbType.Decimal, 16);
                        cmd.Parameters["@paid_rate"].Precision = 16;
                        cmd.Parameters["@paid_rate"].Scale = 4;

                        cmd.Parameters.Add("@scale_rate", System.Data.SqlDbType.Decimal, 16);
                        cmd.Parameters["@scale_rate"].Precision = 16;
                        cmd.Parameters["@scale_rate"].Scale = 4;

                        cmd.Parameters.Add("@cost_code", System.Data.SqlDbType.VarChar, 20);
                        cmd.Parameters.Add("@pay_period", System.Data.SqlDbType.VarChar, 2);

                        cmd.Parameters.Add("@work_units", System.Data.SqlDbType.Decimal, 16);
                        cmd.Parameters["@work_units"].Precision = 16;
                        cmd.Parameters["@work_units"].Scale = 4;

                        cmd.Parameters.Add("@num_100_hrs", System.Data.SqlDbType.Decimal, 5);
                        cmd.Parameters["@num_100_hrs"].Precision = 5;
                        cmd.Parameters["@num_100_hrs"].Scale = 2;

                        cmd.Parameters.Add("@num_150_hrs", System.Data.SqlDbType.Decimal, 5);
                        cmd.Parameters["@num_150_hrs"].Precision = 5;
                        cmd.Parameters["@num_150_hrs"].Scale = 2;

                        cmd.Parameters.Add("@num_200_hrs", System.Data.SqlDbType.Decimal, 5);
                        cmd.Parameters["@num_200_hrs"].Precision = 5;
                        cmd.Parameters["@num_200_hrs"].Scale = 2;

                        cmd.Parameters.Add("@num_oth_hrs", System.Data.SqlDbType.Decimal, 5);
                        cmd.Parameters["@num_oth_hrs"].Precision = 5;
                        cmd.Parameters["@num_oth_hrs"].Scale = 2;

                        cmd.Parameters.Add("@oth_multiplier", System.Data.SqlDbType.Decimal, 5);
                        cmd.Parameters["@oth_multiplier"].Precision = 5;
                        cmd.Parameters["@oth_multiplier"].Scale = 2;

                        cmd.Parameters.Add("@create_datetime", System.Data.SqlDbType.DateTime);
                        cmd.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime);
                        cmd.Parameters.Add("@update_user", System.Data.SqlDbType.Int);
                        cmd.Parameters.Add("@id_contract", System.Data.SqlDbType.BigInt);
                        cmd.Parameters.Add("@update_count", System.Data.SqlDbType.Int);
                        cmd.Parameters.Add("@Is_Deleted", System.Data.SqlDbType.Bit);

                        cmd.Prepare();
                        for (int i = 0; i < InputTable.Rows.Count; i++)
                        {
                            cmd.Parameters["@idInterface_batch"].Value = this.BatchId;
                            if (InputTable.Columns.Contains("idclient_prod_job_num"))
                            {
                                if (InputTable.Rows[i]["idclient_prod_job_num"] == DBNull.Value)
                                    cmd.Parameters["@idclient_prod_job_num"].Value = DBNull.Value;
                                else if (InputTable.Rows[i]["idclient_prod_job_num"].ToString().Equals("0"))
                                    cmd.Parameters["@idclient_prod_job_num"].Value = DBNull.Value;
                                else
                                    cmd.Parameters["@idclient_prod_job_num"].Value = InputTable.Rows[i]["idclient_prod_job_num"].ToString();
                            }
                            else
                                cmd.Parameters["@idclient_prod_job_num"].Value = DBNull.Value;




                            cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["project_city"].ToString().Trim();
                            cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["project_state"].ToString().Trim();
                            // cmd.Parameters["@work_state"].Value = this.ProjectLocation;
                            cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["project_zip"].ToString().Trim();
                            cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["project_country"].ToString().Trim();
                            if (InputTable.Columns.Contains("dworkstart"))
                                dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["dworkstart"].ToString());
                            else if (InputTable.Columns.Contains("date"))
                                dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["date"].ToString());
                            else if (InputTable.Columns.Contains("work_start_date"))
                                dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["work_start_date"].ToString());

                            cmd.Parameters["@work_start_date"].Value = dWorkStart.ToString("yyyy-MM-dd HH:mm:ss");

                            cmd.Parameters["@ssn"].Value = InputTable.Rows[i]["ssn"].ToString().Replace("-", "").Trim();
                            cmd.Parameters["@Alternate_Employee_ID"].Value = InputTable.Rows[i]["EmployeeID"].ToString().Trim();

                            if (InputTable.Columns.Contains("Emp Dept"))
                                cmd.Parameters["@work_department"].Value = InputTable.Rows[i]["Emp Dept"].ToString().Trim();
                            else if (InputTable.Columns.Contains("dept"))
                                cmd.Parameters["@work_department"].Value = InputTable.Rows[i]["dept"].ToString().Trim();
                            else if (InputTable.Columns.Contains("work_department"))
                                cmd.Parameters["@work_department"].Value = InputTable.Rows[i]["work_department"].ToString().Trim();
                            else
                                cmd.Parameters["@work_department"].Value = "";

                            if (InputTable.Columns.Contains("Emp Dept"))
                                cmd.Parameters["@work_division"].Value = InputTable.Rows[i]["Emp Dept"].ToString().Trim();
                            else if (InputTable.Columns.Contains("div"))
                                cmd.Parameters["@work_division"].Value = InputTable.Rows[i]["div"].ToString().Trim();
                            else if (InputTable.Columns.Contains("work_division"))
                                cmd.Parameters["@work_division"].Value = InputTable.Rows[i]["work_division"].ToString().Trim();
                            else 
                                cmd.Parameters["@work_division"].Value = "";

                            if (InputTable.Columns.Contains("PRGL Job Code"))
                                cmd.Parameters["@project_gl"].Value = InputTable.Rows[i]["PRGL Job Code"].ToString().Trim();
                            else if (InputTable.Columns.Contains("project_gl"))
                                cmd.Parameters["@project_gl"].Value = InputTable.Rows[i]["project_gl"].ToString().Trim();
                            else if (InputTable.Columns.Contains("project"))
                                cmd.Parameters["@project_gl"].Value = InputTable.Rows[i]["project"].ToString().Trim();
                            else
                                cmd.Parameters["@project_gl"].Value = "";

                            if (InputTable.Columns.Contains("Event Code"))
                                cmd.Parameters["@job_gl"].Value = InputTable.Rows[i]["Event Code"].ToString().Trim();
                            else if (InputTable.Columns.Contains("job_gl"))
                                cmd.Parameters["@job_gl"].Value = InputTable.Rows[i]["job_gl"].ToString().Trim();
                            else if (InputTable.Columns.Contains("job"))
                                cmd.Parameters["@job_gl"].Value = InputTable.Rows[i]["job"].ToString().Trim();
                            else 
                                cmd.Parameters["@job_gl"].Value = "";

                            String strUnionField = String.Empty;
                            if (InputTable.Columns.Contains("union"))
                                strUnionField = "union";
                            else if (InputTable.Columns.Contains("union_code"))
                                strUnionField = "union_code";
                            else if (InputTable.Columns.Contains("union_id"))
                                strUnionField = "union_id";
                            else
                                strUnionField = "cunionno";
                            if (InputTable.Rows[i][strUnionField].ToString().Trim().Length == 0) cmd.Parameters["@union_code"].Value = "NON";
                            else cmd.Parameters["@union_code"].Value = InputTable.Rows[i][strUnionField].ToString().Trim();

                            if (InputTable.Columns.Contains("Pay Code"))
                                cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["Pay Code"].ToString().Trim();
                            else if (InputTable.Columns.Contains("earnings_code"))
                                cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["earnings_code"].ToString().Trim();
                            else
                                cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["pay_type"].ToString().Trim();
                                

                            if (InputTable.Columns.Contains("performance_type"))
                                cmd.Parameters["@performance_type"].Value = InputTable.Rows[i]["performance_type"].ToString().Trim();
                            else
                                cmd.Parameters["@performance_type"].Value = InputTable.Rows[i]["cperftype"].ToString().Trim();

                            if (InputTable.Columns.Contains("contract_name"))
                                cmd.Parameters["@contract_name"].Value = InputTable.Rows[i]["contract_name"].ToString().Trim();
                            else
                                cmd.Parameters["@contract_name"].Value = InputTable.Rows[i]["conttype"].ToString().Trim();

                            if (InputTable.Columns.Contains("worker_comp_type"))
                                cmd.Parameters["@worker_comp_type"].Value = InputTable.Rows[i]["worker_comp_type"].ToString().Trim();
                            else
                                cmd.Parameters["@worker_comp_type"].Value = InputTable.Rows[i]["cwccode"].ToString().Trim();

                            if (InputTable.Columns.Contains("amount"))
                            {
                                if (InputTable.Rows[i]["amount"].ToString().Trim().Length == 0)
                                    nFlatRate = 0;
                                else
                                    nFlatRate = Convert.ToDecimal(InputTable.Rows[i]["amount"].ToString().Replace("$", "").Trim());
                            }
                            if (InputTable.Columns.Contains("rate"))
                            {
                                if (InputTable.Rows[i]["rate"].ToString().Replace("$", "").Trim().Length == 0)
                                    nHourlyRate = 0;
                                else
                                    nHourlyRate = Convert.ToDecimal(InputTable.Rows[i]["rate"].ToString().Replace("$", "").Trim());
                            }
                            else if (InputTable.Columns.Contains("nrate"))
                            {
                                if (InputTable.Rows[i]["nrate"].ToString().Replace("$", "").Trim().Length == 0)
                                    nHourlyRate = 0;
                                else
                                    nHourlyRate = Convert.ToDecimal(InputTable.Rows[i]["nrate"].ToString().Replace("$", "").Trim());
                            }
                            else if (InputTable.Columns.Contains("hourly_rate"))
                            {
                                if (InputTable.Rows[i]["hourly_rate"].ToString().Replace("$", "").Trim().Length == 0)
                                    nHourlyRate = 0;
                                else
                                {
                                    String strHourlyRate = InputTable.Rows[i]["hourly_rate"].ToString().Replace("$", "").Trim();
                                    strHourlyRate = strHourlyRate.Replace("..", ".");
                                    nHourlyRate = Convert.ToDecimal(strHourlyRate);
                                }
                            }


                            cmd.Parameters["@paid_rate"].Value = (nFlatRate == 0) ? nHourlyRate : nFlatRate;


                            if (InputTable.Columns.Contains("hours"))
                            {
                                try
                                {
                                    cmd.Parameters["@work_units"].Value = Convert.ToDecimal(InputTable.Rows[i]["hours"]);
                                }
                                catch (Exception ex99)
                                {
                                    System.Console.WriteLine("{0}", InputTable.Rows[i]["hours"]);
                                    System.Console.WriteLine("{0}", ex99.Message);
                                    System.Console.WriteLine("{0}", ex99.Source);
                                    System.Console.WriteLine("{0}", ex99.StackTrace);
                                    cmd.Parameters["@work_units"].Value = 0;
                                }
                            }
                            else if (InputTable.Columns.Contains("nunits"))
                            {
                                try
                                {
                                    cmd.Parameters["@work_units"].Value = Convert.ToDecimal(InputTable.Rows[i]["nunits"]);
                                }
                                catch (Exception ex99)
                                {
                                    System.Console.WriteLine("{0}", ex99.Message);
                                    System.Console.WriteLine("{0}", ex99.Source);
                                    System.Console.WriteLine("{0}", ex99.StackTrace);
                                    cmd.Parameters["@work_units"].Value = 0;
                                }
                            }
                            else if (InputTable.Columns.Contains("straight_time_hours"))
                            {
                                try
                                {
                                    cmd.Parameters["@work_units"].Value = Convert.ToDecimal(InputTable.Rows[i]["straight_time_hours"]);
                                }
                                catch (Exception ex99)
                                {
                                    System.Console.WriteLine("{0}", ex99.Message);
                                    System.Console.WriteLine("{0}", ex99.Source);
                                    System.Console.WriteLine("{0}", ex99.StackTrace);
                                    cmd.Parameters["@work_units"].Value = 0;
                                }
                            }


                            if (InputTable.Columns.Contains("scale_rate"))
                            {
                                try
                                {
                                    cmd.Parameters["@scale_rate"].Value = Convert.ToDecimal(InputTable.Rows[i]["scale_rate"]);
                                    strScaleRate = InputTable.Rows[i]["scale_rate"].ToString().Trim();
                                }
                                catch (Exception ex99)
                                {
                                    System.Console.WriteLine("{0}", ex99.Message);
                                    System.Console.WriteLine("{0}", ex99.Source);
                                    System.Console.WriteLine("{0}", ex99.StackTrace);
                                    cmd.Parameters["@scale_rate"].Value = 0;
                                }
                            }
                            else
                            {
                                try
                                {
                                    cmd.Parameters["@scale_rate"].Value = Convert.ToDecimal(InputTable.Rows[i]["nscale"]);
                                }
                                catch (Exception ex99)
                                {
                                    System.Console.WriteLine("{0}", ex99.Message);
                                    System.Console.WriteLine("{0}", ex99.Source);
                                    System.Console.WriteLine("{0}", ex99.StackTrace);
                                    cmd.Parameters["@scale_rate"].Value = 1.0;
                                }
                            }

                            if (InputTable.Columns.Contains("Event Code"))
                                cmd.Parameters["@cost_code"].Value = InputTable.Rows[i]["Event Code"].ToString().Trim();
                            else if (InputTable.Columns.Contains("costcode"))
                                cmd.Parameters["@cost_code"].Value = InputTable.Rows[i]["costcode"].ToString().Trim();
                            else if (InputTable.Columns.Contains("cost_code"))
                                cmd.Parameters["@cost_code"].Value = InputTable.Rows[i]["cost_code"].ToString().Trim();
                            else
                                cmd.Parameters["@cost_code"].Value = "";


                            if (InputTable.Columns.Contains("pay_period"))
                            {
                                if (String.IsNullOrEmpty(InputTable.Rows[i]["pay_period"].ToString().Trim()))
                                    cmd.Parameters["@pay_period"].Value = this.PayPeriod;
                                else
                                    cmd.Parameters["@pay_period"].Value = InputTable.Rows[i]["pay_period"].ToString().Trim();
                            }
                            else if (InputTable.Columns.Contains("cpayperiod"))
                            {
                                if (String.IsNullOrEmpty(InputTable.Rows[i]["cpayperiod"].ToString().Trim()))
                                    cmd.Parameters["@pay_period"].Value = this.PayPeriod;
                                else
                                    cmd.Parameters["@pay_period"].Value = InputTable.Rows[i]["cpayperiod"].ToString().Trim();
                            }

                            String strUnitsField = InputTable.Columns.Contains("nunits") ? "nunits" : InputTable.Columns.Contains("hours") ? "hours" : InputTable.Columns.Contains("straight_time_hours") ? "straight_time_hours" : "total_hours";
                            Decimal nUnitsValue = 0L;
                            try
                            {
                                nUnitsValue = Convert.ToDecimal(InputTable.Rows[i][strUnitsField]);
                            }
                            catch (Exception ex99)
                            {
                                System.Console.WriteLine("{0}", ex99.Message);
                                System.Console.WriteLine("{0}", ex99.Source);
                                System.Console.WriteLine("{0}", ex99.StackTrace);
                                nUnitsValue = 0L;
                            }
                            switch (strScaleRate)
                            {
                                case "1":
                                case "1.0":
                                    cmd.Parameters["@num_100_hrs"].Value = nUnitsValue; // Convert.ToDecimal( InputTable.Rows[i][strUnitsField]);
                                    cmd.Parameters["@num_150_hrs"].Value = "0";
                                    cmd.Parameters["@num_200_hrs"].Value = "0";
                                    cmd.Parameters["@num_oth_hrs"].Value = "0";
                                    cmd.Parameters["@oth_multiplier"].Value = "0";
                                    break;
                                case "1.5":
                                    cmd.Parameters["@num_100_hrs"].Value = "0";
                                    cmd.Parameters["@num_150_hrs"].Value = nUnitsValue; // Convert.ToDecimal( InputTable.Rows[i][strUnitsField]);
                                    cmd.Parameters["@num_200_hrs"].Value = "0";
                                    cmd.Parameters["@num_oth_hrs"].Value = "0";
                                    cmd.Parameters["@oth_multiplier"].Value = "0";
                                    break;
                                case "2":
                                    cmd.Parameters["@num_100_hrs"].Value = "0";
                                    cmd.Parameters["@num_150_hrs"].Value = "0";
                                    cmd.Parameters["@num_200_hrs"].Value = nUnitsValue; // Convert.ToDecimal( InputTable.Rows[i][strUnitsField]);
                                    cmd.Parameters["@num_oth_hrs"].Value = "0";
                                    cmd.Parameters["@oth_multiplier"].Value = "0";
                                    break;
                                default:
                                    cmd.Parameters["@num_100_hrs"].Value = "0";
                                    cmd.Parameters["@num_150_hrs"].Value = "0";
                                    cmd.Parameters["@num_200_hrs"].Value = "0";
                                    cmd.Parameters["@num_oth_hrs"].Value = nUnitsValue; // Convert.ToDecimal( InputTable.Rows[i][strUnitsField]);
                                    if (InputTable.Columns.Contains("scale_rate"))
                                    {
                                        try
                                        {
                                            cmd.Parameters["@oth_multiplier"].Value = Convert.ToDecimal(InputTable.Rows[i]["scale_rate"]);
                                        }
                                        catch (Exception ex99)
                                        {
                                            System.Console.WriteLine("{0}", ex99.Message);
                                            System.Console.WriteLine("{0}", ex99.Source);
                                            System.Console.WriteLine("{0}", ex99.StackTrace);
                                            cmd.Parameters["@oth_multiplier"].Value = 0L;
                                        }

                                    }
                                    else
                                    {
                                        cmd.Parameters["@oth_multiplier"].Value = 0L;
                                    }
                                    break;
                            }
                            cmd.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                            cmd.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                            cmd.Parameters["@update_user"].Value = nCapsPayUserId;
                            cmd.Parameters["@id_contract"].Value = InputTable.Rows[i]["idContract"].ToString().Trim();
                            cmd.Parameters["@update_count"].Value = 0;
                            cmd.Parameters["@Is_Deleted"].Value = 0;
                            cmd.Prepare();
                            //System.Console.WriteLine(cmd.CommandText);
                            // for (int j = 0; j < cmd.Parameters.Count; j++)
                           // {
                            //    System.Console.WriteLine("[{0}]:[{1}]:[{2}]", j, cmd.Parameters[j].ParameterName, cmd.Parameters[j].Value);
                            // }
                            // 2015-06-24 generating an error on wbhub uploads
                            try
                            {
                                cmd.ExecuteNonQuery();
                            }
                            catch (Exception ex99)
                            {
                                System.Console.WriteLine("exception in -> CreateTimeCardUpload::cmd.ExecuteNonQuery()");
                                System.Console.WriteLine(ex99.Source);
                                System.Console.WriteLine(ex99.Message);
                                System.Console.WriteLine(ex99.StackTrace);
                            }
                        }
                        cmd.Dispose();
                    }
                }
                WriteConnection.Close();
                WriteConnection.Dispose();
//                CapsPayInvokeImporter();
//                this.Text = oCaption;
//            }
        }
/*
        public void CreateTimecardUploadMusicTours(object sender, EventArgs e)
        {

            // String[] strPaymentFields = {"Amount", "Per Diem - Non Taxable", "Per Diem-Taxable", "Advance", "Per-Diem Advance", "Misc Deductions", "Reimbursement", "401K"};
            // String[] strPaymentFields = { "Amount", "PerDiemNon", "PerDiemTax", "Advance", "PerDiemAdvance", "MiscDeductions", "Reim"};
            String[] strPaymentFields = { "Amount", "PerDiemNon", "PerDiemTax", "advance_amount", "per_diem_advance", "per_diem_nontaxable", "per_diem_taxable"};

            String strBatchId = CreateCapsPayBatchHeaderRecord("Timecard Upload Music Tour");
            DateTime dWorkStart;
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
            if (this.WriteServer.Trim().Length == 0)
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
            }
            else
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
            }

            WriteConnection.Open();

            if (WriteConnection.State == ConnectionState.Open)
            {
                // System.Console.WriteLine("connection open\n");
                if (InputTable.Rows.Count > 0)
                {
                   System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                    cmd.Connection = WriteConnection;
                    cmd.CommandText = "INSERT INTO vi_interface_timecard (idInterface_batch, " +
                    "work_address_1, " +
                    "work_city, work_state, work_zip, work_country, work_start_date, " +
                    "ssn, work_department, work_division, project_gl, job_gl, " +
                    "union_code, earnings_code, performance_type, contract_name, " +
                    "worker_comp_type, paid_rate, scale_rate, cost_code, pay_period, " +
                    "work_units, num_100_hrs, num_150_hrs, num_200_hrs, num_oth_hrs, " +
                    "oth_multiplier, create_datetime, update_datetime, update_user, id_contract, per_diem_amount) " +
                    "VALUES (@idInterface_batch, " +
                    "@work_address_1, " +
                    "@work_city, @work_state, @work_zip, @work_country, @work_start_date, " +
                    "@ssn, @work_department, @work_division, @project_gl, @job_gl, " +
                    "@union_code, @earnings_code, @performance_type, @contract_name, " +
                    "@worker_comp_type, @paid_rate, @scale_rate, @cost_code, @pay_period, " +
                    "@work_units, @num_100_hrs, @num_150_hrs, @num_200_hrs, @num_oth_hrs, " +
                    "@oth_multiplier, @create_datetime, @update_datetime, @update_user, @id_contract, @per_diem_amount) ";

                    cmd.Parameters.Add("@idInterface_batch", System.Data.SqlDbType.BigInt);
                    cmd.Parameters.Add("@work_address_1", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_city", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_state", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_zip", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_country", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_start_date", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_department", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_division", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@project_gl", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@job_gl", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@union_code", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@earnings_code", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@performance_type", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@contract_name", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@worker_comp_type", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@paid_rate", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@per_diem_amount", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@scale_rate", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@cost_code", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@pay_period", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_units", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@num_100_hrs", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@num_150_hrs", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@num_200_hrs", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@num_oth_hrs", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@oth_multiplier", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@create_datetime", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@update_datetime", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@update_user", System.Data.SqlDbType.Int);
                    cmd.Parameters.Add("@id_contract", System.Data.SqlDbType.BigInt);
                    cmd.Prepare();
                    for (int i = 0; i < InputTable.Rows.Count; i++)
                    {
                        
                        //    dt.Columns.Add("Amount", System.Type.GetType("System.String"));
                        //    dt.Columns.Add("PerDiemNon", System.Type.GetType("System.String"));
                        //    dt.Columns.Add("PerDiemtax", System.Type.GetType("System.String"));
                        //    dt.Columns.Add("Advance", System.Type.GetType("System.String"));
                        //    dt.Columns.Add("PerDiemAdvance", System.Type.GetType("System.String"));
                        //    dt.Columns.Add("MiscDeductions", System.Type.GetType("System.String"));
                        //    dt.Columns.Add("Reim", System.Type.GetType("System.String"));
                        
                        //if ((Convert.ToDecimal("0" + InputTable.Rows[i]["Per Diem"].ToString().Trim())) != 0)
                       // {
                       // }
                         
                        foreach (String strAmountField in strPaymentFields)
                        {
                            if (InputTable.Columns.Contains(strAmountField))
                            {
                                System.Console.WriteLine("{0}:{1}", i, strAmountField);
                                //if ((Convert.ToDecimal("0" + InputTable.Rows[i]["Amount"].ToString().Trim())) != 0)
                                if ((Convert.ToDecimal("0" + InputTable.Rows[i][strAmountField].ToString().Trim())) != 0)
                                {
                                    //this.Text = "Importing: " + (i + 1).ToString() + " of " + InputTable.Rows.Count.ToString() + " timecards";
                                    //this.Refresh();
                                    //Application.DoEvents();
                                    cmd.Parameters["@idInterface_batch"].Value = this.BatchId;
                                    String strWorkState = InputTable.Columns.Contains("work_state") ? InputTable.Rows[i]["work_state"].ToString() : InputTable.Rows[i]["WorkState"].ToString();
                                    String strWorkStateColumnName = InputTable.Columns.Contains("work_state") ? "work_state" : "WorkState";
                                    System.Console.WriteLine(strWorkState);


                                    Boolean bHomeStateOverride = true;
                                    
//                                   switch (InputTable.Rows[i]["performance_type"].ToString().Trim())
//                                    {
//                                        case "BUSD":
//                                            cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["home_state"].ToString();
//                                            cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
//                                            bHomeStateOverride = false;
//                                            break;
//                                        case "DOM":
//                                            cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["home_state"].ToString();
//                                            cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
//                                            bHomeStateOverride = false;
//                                            break;
//                                        case "NAN":
//                                            cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["home_state"].ToString();
//                                            cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();  
//                                            bHomeStateOverride = false;
//                                           break;
//                                    }
                                     

                                    if (bHomeStateOverride)
                                    {
                                        if (InputTable.Rows[i][strWorkStateColumnName].ToString().Equals("HS"))
                                        {
                                            cmd.Parameters["@work_address_1"].Value = InputTable.Rows[i]["home_address_1"].ToString();
                                            //cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                            if (InputTable.Columns.Contains("home_city"))
                                            {
                                                cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                            }
                                            else
                                            {
                                                cmd.Parameters["@work_city"].Value = String.Empty;
                                            }
                                            //cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["home_zip"].ToString().PadRight(5).Substring(0, 5);
                                            //cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["home_country"].ToString();

                                            cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["project_state"].ToString();
                                            cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["project_state"].ToString();
                                            //cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                            cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["project_zip"].ToString().PadRight(5).Substring(0, 5);
                                            cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["project_country"].ToString();


                                        }
                                        else
                                        {
                                            cmd.Parameters["@work_address_1"].Value = " ";
                                            cmd.Parameters["@work_state"].Value = InputTable.Rows[i][strWorkStateColumnName].ToString();
                                            if (InputTable.Columns.Contains("WorkCity"))
                                            {
                                                cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["WorkCity"].ToString();
                                            }
                                            if (InputTable.Columns.Contains("Work_City"))
                                            {
                                                cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["Work_City"].ToString();
                                            }
                                            if (InputTable.Columns.Contains("work_state"))
                                            {
                                                cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["work_state"].ToString();
                                            }

                                            if (InputTable.Columns.Contains("WorkZip"))
                                            {
                                                cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["WorkZip"].ToString().PadRight(5).Substring(0, 5);
                                            }
                                            if (InputTable.Columns.Contains("Work_ZIP"))
                                            {
                                                cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["Work_ZIP"].ToString().PadRight(5).Substring(0, 5);
                                            }
                                            else
                                            {
                                                if (InputTable.Columns.Contains("Work ZIP"))
                                                {
                                                    cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["Work ZIP"].ToString().PadRight(5).Substring(0, 5);
                                                }
                                            }

                                            cmd.Parameters["@work_country"].Value = "US";
                                            cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["earnings_code"].ToString().Trim();
                                        }
                                        if (String.IsNullOrEmpty(cmd.Parameters["@work_zip"].Value.ToString().Trim()))
                                        {
                                            DataTable dtWorkLocation = GetProjectLocation(this.ProjectList, InputTable.Rows[i]["home_state"].ToString());
                                            if (dtWorkLocation.Rows.Count > 0)
                                            {
                                                cmd.Parameters["@work_zip"].Value = dtWorkLocation.Rows[0]["zip"].ToString();
                                            }
                                        }
                                    }
                                    if (InputTable.Columns.Contains("Date"))
                                        dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["Date"].ToString());
                                    else
                                        dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["work_start_date"].ToString());
                                    cmd.Parameters["@work_start_date"].Value = dWorkStart.ToString("yyyy-MM-dd HH:mm:ss");
                                    cmd.Parameters["@ssn"].Value = InputTable.Rows[i]["SSN"].ToString().Replace("-", "").Trim();
                                    cmd.Parameters["@work_department"].Value = String.Empty;
                                    cmd.Parameters["@work_division"].Value = String.Empty;
                                    cmd.Parameters["@project_gl"].Value = String.Empty;
                                    cmd.Parameters["@job_gl"].Value = String.Empty;
                                    String strUnionField = String.Empty;
                                    if (InputTable.Columns.Contains("union"))
                                        strUnionField = "union";
                                    else if (InputTable.Columns.Contains("union_code"))
                                        strUnionField = "union_code";
                                    else if (InputTable.Columns.Contains("union_id"))
                                        strUnionField = "union_id";
                                    else
                                        strUnionField = "cunionno";
                                    if (InputTable.Rows[i][strUnionField].ToString().Trim().Length == 0) cmd.Parameters["@union_code"].Value = "NON";
                                    else cmd.Parameters["@union_code"].Value = InputTable.Rows[i][strUnionField].ToString().Trim();

                                    cmd.Parameters["@performance_type"].Value = InputTable.Rows[i]["performance_type"].ToString().Trim();
                                    cmd.Parameters["@contract_name"].Value = InputTable.Rows[i]["contract_name"].ToString().Trim();
                                    cmd.Parameters["@worker_comp_type"].Value = InputTable.Rows[i]["worker_comp_type"].ToString().Trim();
                                    cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                    cmd.Parameters["@per_diem_amount"].Value = "0";
                                    cmd.Parameters["@scale_rate"].Value = InputTable.Rows[i]["scale_rate"].ToString().Trim();


                                    // cost codes ////////////////////////////////////////////////////////////////////////////
                                    String strCostCodeField = String.Empty;
                                    if (InputTable.Columns.Contains("CostCode"))
                                        strCostCodeField = "CostCode";
                                    else if (InputTable.Columns.Contains("cost_code"))
                                        strCostCodeField = "cost_code";
                                    else if (InputTable.Columns.Contains("cost_codes"))
                                        strCostCodeField = "cost_codes";
                                    if (String.IsNullOrEmpty(strCostCodeField))
                                        cmd.Parameters["@cost_code"].Value = "";
                                    else
                                        cmd.Parameters["@cost_code"].Value = InputTable.Rows[i][strCostCodeField].ToString().Trim();
                                    // ///////////////////////////////////////////////////////////////////////////////////////


                                    cmd.Parameters["@pay_period"].Value = InputTable.Rows[i]["pay_period"].ToString().Trim();
                                    String strWorkUnitsColumn = InputTable.Columns.Contains("nunits") ? "nunits" : InputTable.Columns.Contains("units") ? "units" : InputTable.Columns.Contains("hours") ? "hours" : InputTable.Columns.Contains("total_hours") ? "total_hours" : InputTable.Columns.Contains("straight_time_hours") ? "straight_time_hours" :  String.Empty;


                                    cmd.Parameters["@work_units"].Value = InputTable.Rows[i][strWorkUnitsColumn].ToString().Trim();
                                    switch (InputTable.Rows[i]["scale_rate"].ToString())
                                    {
                                        case "1":
                                        case "1.0":
                                            cmd.Parameters["@num_100_hrs"].Value = InputTable.Rows[i][strWorkUnitsColumn].ToString().Trim();
                                            cmd.Parameters["@num_150_hrs"].Value = "0";
                                            cmd.Parameters["@num_200_hrs"].Value = "0";
                                            cmd.Parameters["@num_oth_hrs"].Value = "0";
                                            cmd.Parameters["@oth_multiplier"].Value = "0";
                                            break;
                                        case "1.5":
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@num_150_hrs"].Value = InputTable.Rows[i][strWorkUnitsColumn].ToString().Trim();
                                            cmd.Parameters["@num_200_hrs"].Value = "0";
                                            cmd.Parameters["@num_oth_hrs"].Value = "0";
                                            cmd.Parameters["@oth_multiplier"].Value = "0";
                                            break;
                                        case "2":
                                        case "2.0":
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@num_150_hrs"].Value = "0";
                                            cmd.Parameters["@num_200_hrs"].Value = InputTable.Rows[i][strWorkUnitsColumn].ToString().Trim();
                                            cmd.Parameters["@num_oth_hrs"].Value = "0";
                                            cmd.Parameters["@oth_multiplier"].Value = "0";
                                            break;
                                        default:
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@num_150_hrs"].Value = "0";
                                            cmd.Parameters["@num_200_hrs"].Value = "0";
                                            cmd.Parameters["@num_oth_hrs"].Value = InputTable.Rows[i][strWorkUnitsColumn].ToString().Trim();
                                            cmd.Parameters["@oth_multiplier"].Value = InputTable.Rows[i]["scale_rate"].ToString().Trim();
                                            break;
                                    }
                                    switch (strAmountField)
                                    {
                                        case "Amount":
                                            break;
                                        case "Per Diem - Non Taxable":
                                        case "PerDiemNon":
                                            cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@per_diem_amount"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            cmd.Parameters["@earnings_code"].Value = "194";
                                            break;
                                        case "Per Diem-Taxable":
                                        case "PerDiemTax":
                                            cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@per_diem_amount"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            cmd.Parameters["@earnings_code"].Value = "193";
                                            break;
                                        case "Advance":
                                            cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            cmd.Parameters["@earnings_code"].Value = "286";
                                            break;
                                        case "Per-Diem Advance":
                                        case "PerDiemAdvance":
                                            cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            cmd.Parameters["@earnings_code"].Value = "194";
                                            break;
                                        case "Misc Deductions":
                                        case "MiscDeductions":
                                            cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            break;
                                        case "Reimbursement":
                                        case "Reimb":
                                            cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            cmd.Parameters["@earnings_code"].Value = "70";
                                            break;
                                        case "401K":
                                            cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            break;
                                    }
                                    cmd.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                    cmd.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                    cmd.Parameters["@update_user"].Value = nCapsPayUserId;
                                    cmd.Parameters["@id_contract"].Value = InputTable.Rows[i]["idContract"].ToString().Trim();
                                    cmd.Prepare();
                                    //System.Console.WriteLine(cmd.CommandText);
                                    cmd.ExecuteNonQuery();
                                }
                            }
                        }
                    } // end for loop
                    cmd.Dispose();
                }
            }
            WriteConnection.Close();
            WriteConnection.Dispose();
            //                this.Text = oCaption;
            //            }
        }




*/


        public void zzz_CreateTimecardUploadMusicTours(object sender, EventArgs e)
        {
            //            if (rbtnEmployees.Checked.Equals(true))
            //            {
            //                this.PostEmployeesToCapsPay();
            //            }
            //            else
            //            {
            /*
             * 
                   Amount	
                   Per Diem - Non Taxable	
                   Per Diem-Taxable	
                   Advance	
                   Per-Diem Advance	
                   Misc Deductions	
                   Reimbursement	
                   401K

                ExcelColumnNamelist.Add("Per Diem - Non Taxable");
                ExcelColumnNamelist.Add("Per Diem-Taxable");
                ExcelColumnNamelist.Add("Advance");
                ExcelColumnNamelist.Add("Per-Diem Advance"); //KIRAN
                ExcelColumnNamelist.Add("Misc Deductions");
                ExcelColumnNamelist.Add("Reimbursement");
                ExcelColumnNamelist.Add("401K");

             * * 
             */

            // String[] strPaymentFields = {"Amount", "Per Diem - Non Taxable", "Per Diem-Taxable", "Advance", "Per-Diem Advance", "Misc Deductions", "Reimbursement", "401K"};
            // String[] strPaymentFields = { "Amount", "PerDiemNon", "PerDiemTax", "Advance", "PerDiemAdvance", "MiscDeductions", "Reim"};
            String[] strPaymentFields = { "Amount", "PerDiemNon", "PerDiemTax"};

            String strBatchId = CreateCapsPayBatchHeaderRecord("Timecard Upload Music Tour");
            DateTime dWorkStart;
            int nCapsPayUserId = GetCapsPayUserId();
            // Interface.Properties.Settings appSettings = new Interface.Properties.Settings();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
            if (this.WriteServer.Trim().Length == 0)
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
            }
            else
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
            }

            WriteConnection.Open();

            if (WriteConnection.State == ConnectionState.Open)
            {
                // System.Console.WriteLine("connection open\n");
                if (InputTable.Rows.Count > 0)
                {
                   System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                    cmd.Connection = WriteConnection;
                    cmd.CommandText = "INSERT INTO vi_interface_timecard (idinterface_batch, " +
                    "work_address_1, " +
                    "work_city, work_state, work_zip, work_country, work_start_date, " +
                    "ssn, work_department, work_division, project_gl, job_gl, " +
                    "union_code, earnings_code, performance_type, contract_name, " +
                    "worker_comp_type, paid_rate, scale_rate, cost_code, pay_period, " +
                    "work_units, num_100_hrs, num_150_hrs, num_200_hrs, num_oth_hrs, " +
                    "oth_multiplier, create_datetime, update_datetime, update_user, id_contract, per_diem_amount) " +
                    "VALUES (@idinterface_batch, " +
                    "@work_address_1, " +
                    "@work_city, @work_state, @work_zip, @work_country, @work_start_date, " +
                    "@ssn, @work_department, @work_division, @project_gl, @job_gl, " +
                    "@union_code, @earnings_code, @performance_type, @contract_name, " +
                    "@worker_comp_type, @paid_rate, @scale_rate, @cost_code, @pay_period, " +
                    "@work_units, @num_100_hrs, @num_150_hrs, @num_200_hrs, @num_oth_hrs, " +
                    "@oth_multiplier, @create_datetime, @update_datetime, @update_user, @id_contract, @per_diem_amount) ";

                    if (this.SchemaFormat.Equals("Column_Name_Id"))
                    {
                    }
                    cmd.Parameters.Add("@idinterface_batch", System.Data.SqlDbType.BigInt);
                    cmd.Parameters.Add("@work_address_1", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_city", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_state", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_zip", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_country", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_start_date", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_department", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_division", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@project_gl", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@job_gl", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@union_code", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@earnings_code", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@performance_type", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@contract_name", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@worker_comp_type", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@paid_rate", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@per_diem_amount", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@scale_rate", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@cost_code", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@pay_period", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_units", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@num_100_hrs", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@num_150_hrs", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@num_200_hrs", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@num_oth_hrs", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@oth_multiplier", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@create_datetime", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@update_datetime", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@update_user", System.Data.SqlDbType.Int);
                    cmd.Parameters.Add("@id_contract", System.Data.SqlDbType.BigInt);
                    cmd.Prepare();
                    for (int i = 0; i < InputTable.Rows.Count; i++)
                    {
                        /*
                            dt.Columns.Add("Amount", System.Type.GetType("System.String"));
                            dt.Columns.Add("PerDiemNon", System.Type.GetType("System.String"));
                            dt.Columns.Add("PerDiemtax", System.Type.GetType("System.String"));
                            dt.Columns.Add("Advance", System.Type.GetType("System.String"));
                            dt.Columns.Add("PerDiemAdvance", System.Type.GetType("System.String"));
                            dt.Columns.Add("MiscDeductions", System.Type.GetType("System.String"));
                            dt.Columns.Add("Reim", System.Type.GetType("System.String"));
                        */
                        /*if ((Convert.ToDecimal("0" + InputTable.Rows[i]["Per Diem"].ToString().Trim())) != 0)
                        {
                        }
                         */
                        foreach (String strAmountField in strPaymentFields)
                        {
                            System.Console.WriteLine("{0}:{1}", i, strAmountField);
                            //if ((Convert.ToDecimal("0" + InputTable.Rows[i]["Amount"].ToString().Trim())) != 0)
                            if ((Convert.ToDecimal("0" + InputTable.Rows[i][strAmountField].ToString().Trim())) != 0)
                            {
                                //this.Text = "Importing: " + (i + 1).ToString() + " of " + InputTable.Rows.Count.ToString() + " timecards";
                                //this.Refresh();
                                //Application.DoEvents();
                                cmd.Parameters["@idinterface_batch"].Value = this.BatchId;
                                String strWorkState = InputTable.Rows[i]["WorkState"].ToString();
                                System.Console.WriteLine(strWorkState);


                                Boolean bHomeStateOverride = true;
                            /*                                
                               switch (InputTable.Rows[i]["performance_type"].ToString().Trim())
                                {
                                    case "BUSD":
                                        cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["home_state"].ToString();
                                        cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                        bHomeStateOverride = true;
                                        break;
                                    case "DOM":
                                        cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["home_state"].ToString();
                                        cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                        bHomeStateOverride = false;
                                        break;
                                    case "NAN":
                                        cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["home_state"].ToString();
                                        cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();  
                                        bHomeStateOverride = false;
                                        break;
                                }
                             */


                                if (bHomeStateOverride || InputTable.Rows[i]["performance_type"].ToString().Trim().Equals("BUSD"))
                                {
                                    if (InputTable.Rows[i]["performance_type"].ToString().Trim().Equals("BUSD"))
                                    {
                                        cmd.Parameters["@work_address_1"].Value = InputTable.Rows[i]["home_address_1"].ToString();
                                        //cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                        if (InputTable.Columns.Contains("home_city"))
                                        {
                                            cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                        }
                                        else
                                        {
                                            cmd.Parameters["@work_city"].Value = String.Empty;
                                        }
                                        //cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["home_zip"].ToString().PadRight(5).Substring(0, 5);
                                        //cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["home_country"].ToString();

                                        cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["project_state"].ToString();
                                        cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["project_state"].ToString();
                                        //cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                        cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["project_zip"].ToString().PadRight(10).Substring(0, 10);
                                        cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["project_country"].ToString();


                                    }
                                    else if ((InputTable.Rows[i]["WorkState"].ToString().Equals("HS")) || (InputTable.Rows[i]["work_state"].ToString().Equals("HS")))
                                    {
                                        cmd.Parameters["@work_address_1"].Value = " ";
                                        if (InputTable.Columns.Contains("home_state"))
                                        {
                                            cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                        }
                                        else
                                        {
                                            cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["WorkState"].ToString();
                                        }
                                        if (InputTable.Columns.Contains("WorkCity"))
                                        {
                                            cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["WorkCity"].ToString();
                                        }
                                        else if (InputTable.Columns.Contains("Work_City"))
                                        {
                                            cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["Work_City"].ToString();
                                        }
                                        if (InputTable.Columns.Contains("work_zip"))
                                        {
                                            cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["work_zip"].ToString().PadRight(10).Substring(0, 10);
                                        }
                                        else if (InputTable.Columns.Contains("WorkZip"))
                                        {
                                            cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["WorkZip"].ToString().PadRight(10).Substring(0, 10);
                                        }
                                        else if (InputTable.Columns.Contains("Work_ZIP"))
                                        {
                                            cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["Work_ZIP"].ToString().PadRight(10).Substring(0, 10);
                                        }
                                        else
                                        {
                                            if (InputTable.Columns.Contains("Work ZIP"))
                                            {
                                                cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["Work ZIP"].ToString().PadRight(10).Substring(0, 10);
                                            }
                                        }

                                        cmd.Parameters["@work_country"].Value = "US";
                                        cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["earnings_code"].ToString().Trim();
                                    }
                                    else
                                    {
                                        cmd.Parameters["@work_address_1"].Value = " ";
                                        if (InputTable.Columns.Contains("home_state"))
                                        {
                                            cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                        }
                                        else 
                                        {
                                            cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["WorkState"].ToString();
                                        }
                                        if (InputTable.Columns.Contains("WorkCity"))
                                        {
                                            cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["WorkCity"].ToString();
                                        }
                                        if (InputTable.Columns.Contains("Work_City"))
                                        {
                                            cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["Work_City"].ToString();
                                        }
                                        if (InputTable.Columns.Contains("WorkZip"))
                                        {
                                            cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["WorkZip"].ToString().PadRight(10).Substring(0, 10);
                                        }
                                        if (InputTable.Columns.Contains("Work_ZIP"))
                                        {
                                            cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["Work_ZIP"].ToString().PadRight(10).Substring(0, 10);
                                        }
                                        else
                                        {
                                            if (InputTable.Columns.Contains("Work ZIP"))
                                            {
                                                cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["Work ZIP"].ToString().PadRight(10).Substring(0, 10);
                                            }
                                        }

                                        cmd.Parameters["@work_country"].Value = "US";
                                        cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["earnings_code"].ToString().Trim();
                                    }
                                }
                                dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["Date"].ToString());
                                cmd.Parameters["@work_start_date"].Value = dWorkStart.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@ssn"].Value = InputTable.Rows[i]["SSN"].ToString().Replace("-", "").Trim();
                                cmd.Parameters["@work_department"].Value = String.Empty;
                                cmd.Parameters["@work_division"].Value = String.Empty;
                                cmd.Parameters["@project_gl"].Value = String.Empty;
                                cmd.Parameters["@job_gl"].Value = String.Empty;
                                cmd.Parameters["@union_code"].Value = "NON";

                                cmd.Parameters["@performance_type"].Value = InputTable.Rows[i]["performance_type"].ToString().Trim();
                                cmd.Parameters["@contract_name"].Value = InputTable.Rows[i]["contract_name"].ToString().Trim();
                                cmd.Parameters["@worker_comp_type"].Value = InputTable.Rows[i]["worker_comp_type"].ToString().Trim();
                                cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                cmd.Parameters["@per_diem_amount"].Value = "0";
                                cmd.Parameters["@scale_rate"].Value = InputTable.Rows[i]["scale_rate"].ToString().Trim();
                                cmd.Parameters["@cost_code"].Value = InputTable.Rows[i]["CostCode"].ToString().Trim();
                                cmd.Parameters["@pay_period"].Value = InputTable.Rows[i]["pay_period"].ToString().Trim();
                                cmd.Parameters["@work_units"].Value = InputTable.Rows[i]["nunits"].ToString().Trim();
                                switch (InputTable.Rows[i]["scale_rate"].ToString())
                                {
                                    case "1":
                                        cmd.Parameters["@num_100_hrs"].Value = InputTable.Rows[i]["nunits"].ToString().Trim();
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    case "1.5":
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = InputTable.Rows[i]["nunits"].ToString().Trim();
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    case "2":
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = InputTable.Rows[i]["nunits"].ToString().Trim();
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    default:
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = InputTable.Rows[i]["nunits"].ToString().Trim();
                                        cmd.Parameters["@oth_multiplier"].Value = InputTable.Rows[i]["scale_rate"].ToString().Trim();
                                        break;
                                }
                                switch (strAmountField)
                                {
                                    case "Amount":
                                        break;
                                    case "Per Diem - Non Taxable":
                                    case "PerDiemNon":
                                        cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim(); 
                                        cmd.Parameters["@per_diem_amount"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@work_units"].Value = "1";
                                        cmd.Parameters["@scale_rate"].Value = "1";
                                        cmd.Parameters["@num_oth_hrs"].Value = "1";
                                        cmd.Parameters["@oth_multiplier"].Value = "1";
                                        cmd.Parameters["@earnings_code"].Value = "194";
                                        break; 
                                    case "Per Diem-Taxable":
                                    case "PerDiemTax":
                                        cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                        cmd.Parameters["@per_diem_amount"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@work_units"].Value = "1";
                                        cmd.Parameters["@scale_rate"].Value = "1";
                                        cmd.Parameters["@num_oth_hrs"].Value = "1";
                                        cmd.Parameters["@oth_multiplier"].Value = "1";
                                        cmd.Parameters["@earnings_code"].Value = "193";
                                        break;
                                    case "Advance":
                                        cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@work_units"].Value = "1";
                                        cmd.Parameters["@scale_rate"].Value = "1";
                                        cmd.Parameters["@num_oth_hrs"].Value = "1";
                                        cmd.Parameters["@oth_multiplier"].Value = "1";
                                        cmd.Parameters["@earnings_code"].Value = "286";
                                        break;
                                    case "Per-Diem Advance":
                                    case "PerDiemAdvance":
                                        cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@work_units"].Value = "1";
                                        cmd.Parameters["@scale_rate"].Value = "1";
                                        cmd.Parameters["@num_oth_hrs"].Value = "1";
                                        cmd.Parameters["@oth_multiplier"].Value = "1";
                                        cmd.Parameters["@earnings_code"].Value = "194";
                                        break;
                                    case "Misc Deductions":
                                    case "MiscDeductions":
                                        cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@work_units"].Value = "1";
                                        cmd.Parameters["@scale_rate"].Value = "1";
                                        cmd.Parameters["@num_oth_hrs"].Value = "1";
                                        cmd.Parameters["@oth_multiplier"].Value = "1";
                                        break;
                                    case "Reimbursement":
                                    case "Reimb":
                                        cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@work_units"].Value = "1";
                                        cmd.Parameters["@scale_rate"].Value = "1";
                                        cmd.Parameters["@num_oth_hrs"].Value = "1";
                                        cmd.Parameters["@oth_multiplier"].Value = "1";
                                        cmd.Parameters["@earnings_code"].Value = "70";
                                        break;
                                    case "401K":
                                        cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@work_units"].Value = "1";
                                        cmd.Parameters["@scale_rate"].Value = "1";
                                        cmd.Parameters["@num_oth_hrs"].Value = "1";
                                        cmd.Parameters["@oth_multiplier"].Value = "1";
                                        break;
                                }
                                cmd.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@update_user"].Value = nCapsPayUserId;
                                cmd.Parameters["@id_contract"].Value = InputTable.Rows[i]["idContract"].ToString().Trim();
                                cmd.Prepare();
                                //System.Console.WriteLine(cmd.CommandText);
                                cmd.ExecuteNonQuery();
                            }
                        }
                    } // end for loop
                    cmd.Dispose();
                }
            }
            WriteConnection.Close();
            WriteConnection.Dispose();
            //                this.Text = oCaption;
            //            }
        }


        public void CreateTimecardUploadMusicTours(object sender, EventArgs e)
        {
            
            //            if (rbtnEmployees.Checked.Equals(true))
            //            {
            //                this.PostEmployeesToCapsPay();
            //            }
            //            else
            //            {
            /*
             * 
                   Amount	
                   Per Diem - Non Taxable	
                   Per Diem-Taxable	
                   Advance	
                   Per-Diem Advance	
                   Misc Deductions	
                   Reimbursement	
                   401K

                ExcelColumnNamelist.Add("Per Diem - Non Taxable");
                ExcelColumnNamelist.Add("Per Diem-Taxable");
                ExcelColumnNamelist.Add("Advance");
                ExcelColumnNamelist.Add("Per-Diem Advance"); //KIRAN
                ExcelColumnNamelist.Add("Misc Deductions");
                ExcelColumnNamelist.Add("Reimbursement");
                ExcelColumnNamelist.Add("401K");

             * * 
             */

            // String[] strPaymentFields = {"Amount", "Per Diem - Non Taxable", "Per Diem-Taxable", "Advance", "Per-Diem Advance", "Misc Deductions", "Reimbursement", "401K"};
            // String[] strPaymentFields = { "Amount", "PerDiemNon", "PerDiemTax", "Advance", "PerDiemAdvance", "MiscDeductions", "Reim"};
            // String[] strPaymentFields = { "Amount", "PerDiemNon", "PerDiemTax" };
            String[] strPaymentFields = { "Amount", "PerDiemNon", "PerDiemTax", "Per Diem - Non Taxable", "Per Diem-Taxable", "Advance", "Per-Diem Advance", "Misc Deductions", "Reimbursement", "401K" };
            String strHomeState = String.Empty;
            String strWorkState = String.Empty;
            String strWorkStateColumn = String.Empty;
            String strWorkStartDateColumn = String.Empty;
            String strCostCodeColumn = String.Empty;
            String strWorkUnitsColumn = String.Empty;
            DataTable dtProjectLocation = new DataTable();
            Boolean bSuccess = false;
            String strWorkStartOutput = String.Empty;
            System.DateTime dtWorkStartOutput = new DateTime();

            String strBatchId = CreateCapsPayBatchHeaderRecord("Timecard Upload Music Tour");
            System.DateTime dWorkStart;
            int nCapsPayUserId = GetCapsPayUserId();
            // Interface.Properties.Settings appSettings = new Interface.Properties.Settings();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
            if (this.WriteServer.Trim().Length == 0)
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
            }
            else
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
            }

            WriteConnection.Open();

            if (WriteConnection.State == ConnectionState.Open)
            {
                // System.Console.WriteLine("connection open\n");
                if (InputTable.Rows.Count > 0)
                {
                   System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                    cmd.Connection = WriteConnection;
                    if (this.SchemaFormat.Equals("idColumnName"))
                    {
                        cmd.CommandText = "INSERT INTO vi_interface_timecard (idinterface_batch, " +
                        "work_address_1, " +
                        "work_city, work_state, work_zip, work_country, work_start_date, " +
                        "ssn, work_department, work_division, project_gl, job_gl, " +
                        "union_code, earnings_code, performance_type, contract_name, " +
                        "worker_comp_type, paid_rate, scale_rate, cost_code, pay_period, " +
                        "work_units, num_100_hrs, num_150_hrs, num_200_hrs, num_oth_hrs, " +
                        "oth_multiplier, create_datetime, update_datetime, update_user, id_contract, per_diem_amount, is_deduction, update_count, deleted, idclient_prod_job_num) " +
                        "VALUES (@idinterface_batch, " +
                        "@work_address_1, " +
                        "@work_city, @work_state, @work_zip, @work_country, @work_start_date, " +
                        "@ssn, @work_department, @work_division, @project_gl, @job_gl, " +
                        "@union_code, @earnings_code, @performance_type, @contract_name, " +
                        "@worker_comp_type, @paid_rate, @scale_rate, @cost_code, @pay_period, " +
                        "@work_units, @num_100_hrs, @num_150_hrs, @num_200_hrs, @num_oth_hrs, " +
                        "@oth_multiplier, @create_datetime, @update_datetime, @update_user, @id_contract, @per_diem_amount, @is_deduction, @Update_Count, @Is_Deleted, @idclient_prod_job_num) ";
                    }
                    else
                    {
                        cmd.CommandText = "INSERT INTO CapsPay.vi_interface_timecard (interface_batch_id, " +
                        "work_address_1, " +
                        "work_city, work_state, work_zip, work_country, work_start_date, " +
                        "ssn, work_department, work_division, project_gl, job_gl, " +
                        "union_code, earnings_code, performance_type, contract_name, " +
                        "worker_comp_type, paid_rate, scale_rate, cost_code, pay_period, " +
                        "work_units, num_100_hrs, num_150_hrs, num_200_hrs, num_oth_hrs, " +
                        "oth_multiplier, created_on, updated_on, updated_by, contract_id, per_diem_amount, is_deduction, Update_Count, Is_Deleted, client_prod_job_num, Alternate_Employee_ID) " +
                        "VALUES (@idinterface_batch, " +
                        "@work_address_1, " +
                        "@work_city, @work_state, @work_zip, @work_country, @work_start_date, " +
                        "@ssn, @work_department, @work_division, @project_gl, @job_gl, " +
                        "@union_code, @earnings_code, @performance_type, @contract_name, " +
                        "@worker_comp_type, @paid_rate, @scale_rate, @cost_code, @pay_period, " +
                        "@work_units, @num_100_hrs, @num_150_hrs, @num_200_hrs, @num_oth_hrs, " +
                        "@oth_multiplier, @create_datetime, @update_datetime, @update_user, @id_contract, @per_diem_amount, @is_deduction, @Update_Count, @Is_Deleted, @idclient_prod_job_num, @Alternate_Employee_ID) ";
                    }

                    cmd.Parameters.Add("@idinterface_batch", System.Data.SqlDbType.BigInt);
                    cmd.Parameters.Add("@work_address_1", System.Data.SqlDbType.VarChar, 40);
                    cmd.Parameters.Add("@work_city", System.Data.SqlDbType.VarChar, 30);
                    cmd.Parameters.Add("@work_state", System.Data.SqlDbType.VarChar, 2);
                    cmd.Parameters.Add("@work_zip", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@work_country", System.Data.SqlDbType.VarChar, 3);
                    cmd.Parameters.Add("@work_start_date", System.Data.SqlDbType.DateTime);
                    cmd.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar, 11);
                    cmd.Parameters.Add("@Alternate_Employee_ID", System.Data.SqlDbType.VarChar, 20);
                    cmd.Parameters.Add("@work_department", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@work_division", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@project_gl", System.Data.SqlDbType.VarChar, 12);
                    cmd.Parameters.Add("@job_gl", System.Data.SqlDbType.VarChar, 12);
                    cmd.Parameters.Add("@union_code", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@earnings_code", System.Data.SqlDbType.VarChar, 40);
                    cmd.Parameters.Add("@performance_type", System.Data.SqlDbType.VarChar, 20);
                    cmd.Parameters.Add("@contract_name", System.Data.SqlDbType.VarChar, 128);
                    cmd.Parameters.Add("@worker_comp_type", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@paid_rate", System.Data.SqlDbType.Decimal, 16);
                    cmd.Parameters["@paid_rate"].Precision = 16;
                    cmd.Parameters["@paid_rate"].Scale = 4;

                    cmd.Parameters.Add("@scale_rate", System.Data.SqlDbType.Decimal, 16);
                    cmd.Parameters["@scale_rate"].Precision = 16;
                    cmd.Parameters["@scale_rate"].Scale = 4;

                    cmd.Parameters.Add("@cost_code", System.Data.SqlDbType.VarChar, 20);
                    cmd.Parameters.Add("@pay_period", System.Data.SqlDbType.VarChar, 2);

                    cmd.Parameters.Add("@work_units", System.Data.SqlDbType.Decimal, 16);
                    cmd.Parameters["@work_units"].Precision = 16;
                    cmd.Parameters["@work_units"].Scale = 4;

                    cmd.Parameters.Add("@num_100_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_100_hrs"].Precision = 5;
                    cmd.Parameters["@num_100_hrs"].Scale = 2;

                    cmd.Parameters.Add("@num_150_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_150_hrs"].Precision = 5;
                    cmd.Parameters["@num_150_hrs"].Scale = 2;

                    cmd.Parameters.Add("@num_200_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_200_hrs"].Precision = 5;
                    cmd.Parameters["@num_200_hrs"].Scale = 2;

                    cmd.Parameters.Add("@num_oth_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_oth_hrs"].Precision = 5;
                    cmd.Parameters["@num_oth_hrs"].Scale = 2;

                    cmd.Parameters.Add("@oth_multiplier", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@oth_multiplier"].Precision = 5;
                    cmd.Parameters["@oth_multiplier"].Scale = 2;

                    cmd.Parameters.Add("@per_diem_amount", System.Data.SqlDbType.Decimal, 16);
                    cmd.Parameters["@per_diem_amount"].Precision = 16;
                    cmd.Parameters["@per_diem_amount"].Scale = 2;

                    cmd.Parameters.Add("@create_datetime", System.Data.SqlDbType.DateTime);
                    cmd.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime);
                    cmd.Parameters.Add("@update_user", System.Data.SqlDbType.Int);
                    cmd.Parameters.Add("@id_contract", System.Data.SqlDbType.BigInt);
                    cmd.Parameters.Add("@is_deduction", System.Data.SqlDbType.Int);
                    cmd.Parameters.Add("@Update_Count", System.Data.SqlDbType.BigInt);
                    cmd.Parameters.Add("@Is_Deleted", System.Data.SqlDbType.Bit);
                    cmd.Parameters.Add("@idclient_prod_job_num", System.Data.SqlDbType.BigInt);

                    cmd.Prepare();
                    for (int i = 0; i < InputTable.Rows.Count; i++)
                    {



                        /*
                            dt.Columns.Add("Amount", System.Type.GetType("System.String"));
                            dt.Columns.Add("PerDiemNon", System.Type.GetType("System.String"));
                            dt.Columns.Add("PerDiemtax", System.Type.GetType("System.String"));
                            dt.Columns.Add("Advance", System.Type.GetType("System.String"));
                            dt.Columns.Add("PerDiemAdvance", System.Type.GetType("System.String"));
                            dt.Columns.Add("MiscDeductions", System.Type.GetType("System.String"));
                            dt.Columns.Add("Reim", System.Type.GetType("System.String"));
                        */
                        /*if ((Convert.ToDecimal("0" + InputTable.Rows[i]["Per Diem"].`().Trim())) != 0)
                        {
                        }
                         */
                        dtProjectLocation = this.GetProjectLocation(this.ProjectList, InputTable.Rows[i]["home_state"].ToString());

                        foreach (String strAmountField in strPaymentFields)
                        {
                            if (InputTable.Columns.Contains(strAmountField))
                            {
                                System.Console.WriteLine("{0}:{1}", i, strAmountField);
                                //if ((Convert.ToDecimal("0" + InputTable.Rows[i]["Amount"].ToString().Trim())) != 0)
                                if ((Convert.ToDecimal("0" + InputTable.Rows[i][strAmountField].ToString().Trim())) != 0)
                                {
                                    //this.Text = "Importing: " + (i + 1).ToString() + " of " + InputTable.Rows.Count.ToString() + " timecards";
                                    //this.Refresh();
                                    //Application.DoEvents();
                                    cmd.Parameters["@idinterface_batch"].Value = this.BatchId;
                                    if (InputTable.Columns.Contains("WorkState"))
                                    {
                                        strWorkStateColumn = "WorkState";
                                    }
                                    else
                                    {

                                        strWorkStateColumn = "work_state";
                                    }
                                    strWorkState = InputTable.Rows[i][strWorkStateColumn].ToString();

                                    System.Console.WriteLine(strWorkState);
                                    Boolean bHomeStateOverride = true;

                                    if (InputTable.Columns.Contains("idclient_prod_job_num"))
                                    {
                                        if (InputTable.Rows[i]["idclient_prod_job_num"] == DBNull.Value)
                                            cmd.Parameters["@idclient_prod_job_num"].Value = DBNull.Value;
                                        else if (InputTable.Rows[i]["idclient_prod_job_num"].ToString().Equals("0"))
                                            cmd.Parameters["@idclient_prod_job_num"].Value = DBNull.Value;
                                        else
                                            cmd.Parameters["@idclient_prod_job_num"].Value = InputTable.Rows[i]["idclient_prod_job_num"].ToString();
                                    }
                                    else
                                        cmd.Parameters["@idclient_prod_job_num"].Value = DBNull.Value;

                                    if (InputTable.Columns.Contains("work_start_date"))
                                    {
                                        strWorkStartDateColumn = "work_start_date";
                                    }
                                    else
                                    {
                                        strWorkStartDateColumn = "Date";
                                    }
                                    if (InputTable.Columns.Contains("CostCode"))
                                    {
                                        strCostCodeColumn = "CostCode";
                                    }
                                    else
                                    {
                                        strCostCodeColumn = "cost_code";
                                    }
                                    if (InputTable.Columns.Contains("nunits"))
                                    {
                                        strWorkUnitsColumn = "nunits";
                                    }
                                    else
                                    {
                                        strWorkUnitsColumn = "work_units";
                                    }

                                    /*
                                   switch (InputTable.Rows[i]["performance_type"].ToString().Trim())
                                    {
                                        case "BUSD":
                                            cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["home_state"].ToString();
                                            cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                            bHomeStateOverride = false;
                                            break;
                                        case "DOM":
                                            cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["home_state"].ToString();
                                            cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                            bHomeStateOverride = false;
                                            break;
                                        case "NAN":
                                            cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["home_state"].ToString();
                                            cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();  
                                            bHomeStateOverride = false;
                                            break;
                                    }
                                     */


                                    // fixme: 2015-08-13
                                    if (bHomeStateOverride || InputTable.Rows[i]["performance_type"].ToString().Trim().Equals("BUSD"))
                                    {
                                        // if (InputTable.Rows[i][strWorkStateColumn].ToString().Equals("HS") || InputTable.Rows[i]["performance_type"].ToString().Trim().Equals("BUSD"))
                                        if (InputTable.Rows[i]["performance_type"].ToString().Trim().Equals("BUSD"))
                                        {
                                            // cmd.Parameters["@work_address_1"].Value = InputTable.Rows[i]["home_address_1"].ToString();
                                            if (dtProjectLocation.Rows.Count > 0)
                                            {
                                                cmd.Parameters["@work_address_1"].Value = dtProjectLocation.Rows[0]["address_1"].ToString();
                                                //cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                                /*
                                                if (InputTable.Columns.Contains("home_city"))
                                                {
                                                    cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                                }
                                                else
                                                {
                                                    cmd.Parameters["@work_city"].Value = String.Empty;
                                                }
                                                */
                                                //cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["home_zip"].ToString().PadRight(5).Substring(0, 5);
                                                //cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["home_country"].ToString();

                                                cmd.Parameters["@earnings_code"].Value = dtProjectLocation.Rows[0]["state"].ToString();
                                                cmd.Parameters["@work_state"].Value = dtProjectLocation.Rows[0]["state"].ToString();
                                                cmd.Parameters["@work_city"].Value = dtProjectLocation.Rows[0]["city"].ToString();
                                                //cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                                cmd.Parameters["@work_zip"].Value = dtProjectLocation.Rows[0]["zip"].ToString().PadRight(10).Substring(0, 10);
                                                cmd.Parameters["@work_country"].Value = dtProjectLocation.Rows[0]["country"].ToString();
                                            }
                                            else
                                            {

                                                cmd.Parameters["@work_address_1"].Value = "error finding project location";
                                                //cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                                /*
                                                if (InputTable.Columns.Contains("home_city"))
                                                {
                                                    cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                                }
                                                else
                                                {
                                                    cmd.Parameters["@work_city"].Value = String.Empty;
                                                }
                                                */
                                                //cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["home_zip"].ToString().PadRight(5).Substring(0, 5);
                                                //cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["home_country"].ToString();

                                                cmd.Parameters["@earnings_code"].Value = "";
                                                cmd.Parameters["@work_state"].Value = "";
                                                cmd.Parameters["@work_city"].Value = "";
                                                //cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                                cmd.Parameters["@work_zip"].Value = "";
                                                cmd.Parameters["@work_country"].Value = "";
                                            }
                                       }
                                        else //if (InputTable.Rows[i][strWorkStateColumn].ToString().Equals("HS")
                                        {
                                            cmd.Parameters["@work_address_1"].Value = " ";
                                            if (InputTable.Columns.Contains("home_state"))
                                                cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                            else 
                                                cmd.Parameters["@work_state"].Value = InputTable.Rows[i][strWorkStateColumn].ToString();
                                            // cmd.Parameters["@work_state"].Value = this.ProjectLocation;
                                            if (InputTable.Columns.Contains("WorkCity"))
                                            {
                                                cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["WorkCity"].ToString();
                                            }
                                            else
                                            {
                                                if (InputTable.Columns.Contains("Work_City"))
                                                {
                                                    cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["Work_City"].ToString();
                                                }
                                                else 
                                                    cmd.Parameters["@work_city"].Value = "";
                                            }
                                            if (InputTable.Columns.Contains("WorkZip"))
                                            {
                                                cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["WorkZip"].ToString().PadRight(10).Substring(0, 10);
                                            }
                                            else if (InputTable.Columns.Contains("work_zip"))
                                            {
                                                cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["work_zip"].ToString().PadRight(10).Substring(0, 10);
                                            }
                                            else if (InputTable.Columns.Contains("Work_ZIP"))
                                            {
                                                cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["Work_ZIP"].ToString().PadRight(10).Substring(0, 10);
                                            }
                                            else
                                            {
                                                if (InputTable.Columns.Contains("Work ZIP"))
                                                {
                                                    cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["Work ZIP"].ToString().PadRight(10).Substring(0, 10);
                                                }
                                                else
                                                    cmd.Parameters["@work_zip"].Value = "";
                                            }

                                            // if (InputTable.Rows[i]["Work ZIP"].ToString()
                                            if (InputTable.Columns.Contains("home_country"))
                                                cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["home_country"].ToString();
                                            else 
                                                cmd.Parameters["@work_country"].Value = "US";
                                            // cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["earnings_code"].ToString().Trim();
                                            // cmd.Parameters["@earnings_code"].Value = strWorkState;
                                            if (InputTable.Columns.Contains("work_state"))
                                            {
                                                if (InputTable.Rows[i]["work_state"].ToString().ToUpper().Substring(0, 2).Equals("HS"))
                                                    cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["home_state"].ToString();
                                                else
                                                    cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["work_state"].ToString();
                                            }
                                            else
                                                cmd.Parameters["@earnings_code"].Value = strWorkState;
                                            // cmd.Parameters["@earnings_code"].Value = cmd.Parameters["@work_state"].Value;
                                            // cmd.Parameters["@work_state"].Value = InputTable.Rows[i][strWorkStateColumn].ToString();
                                            // cmd.Parameters["@work_state"].Value = this.ProjectLocation;
                                        }
                                    }
                                    try
                                    {
                                        dWorkStart = Convert.ToDateTime(InputTable.Rows[i][strWorkStartDateColumn].ToString());
                                    }
                                    catch
                                    {
                                        Boolean bValidDate = false;
                                        Double nExcelDateTime = 0;
                                        String strDateValueOutput = String.Empty;
                                        DateTime dtValue;
                                        String strIncomingDateValue = InputTable.Rows[i][strWorkStartDateColumn].ToString();

                                        bValidDate = DateTime.TryParse(InputTable.Rows[i][strWorkStartDateColumn].ToString(), out dtValue);
                                        if ((!bValidDate) && (strIncomingDateValue.Trim().Length > 0))
                                        {
                                            try
                                            {
                                                nExcelDateTime = Convert.ToDouble(InputTable.Rows[i][strWorkStartDateColumn].ToString());
                                                strDateValueOutput = DateTime.FromOADate(nExcelDateTime).ToString();
                                                bValidDate = DateTime.TryParse(strDateValueOutput, out dtValue);
                                            }
                                            catch (Exception exInner)
                                            {
                                                bValidDate = false;
                                                System.Console.WriteLine(exInner.Message);
                                                System.Console.WriteLine(exInner.StackTrace);
                                            }
                                        }
                                        dWorkStart = dtValue;
                                    }
                                    cmd.Parameters["@is_deduction"].Value = 0;
                                    cmd.Parameters["@work_start_date"].Value = dWorkStart.ToString("yyyy-MM-dd HH:mm:ss");
                                    cmd.Parameters["@ssn"].Value = InputTable.Rows[i]["SSN"].ToString().Replace("-", "").Trim();
                                    cmd.Parameters["@Alternate_Employee_ID"].Value = InputTable.Rows[i]["EmployeeID"].ToString().Trim();
                                    cmd.Parameters["@work_department"].Value = String.Empty;
                                    cmd.Parameters["@work_division"].Value = String.Empty;
                                    cmd.Parameters["@project_gl"].Value = String.Empty;
                                    cmd.Parameters["@job_gl"].Value = String.Empty;
                                    cmd.Parameters["@union_code"].Value = "NON";

                                    cmd.Parameters["@performance_type"].Value = InputTable.Rows[i]["performance_type"].ToString().Trim();
                                    cmd.Parameters["@contract_name"].Value = InputTable.Rows[i]["contract_name"].ToString().Trim();
                                    cmd.Parameters["@worker_comp_type"].Value = InputTable.Rows[i]["worker_comp_type"].ToString().Trim();
                                    cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                    cmd.Parameters["@per_diem_amount"].Value = "0";
                                    cmd.Parameters["@scale_rate"].Value = InputTable.Rows[i]["scale_rate"].ToString().Trim();
                                    cmd.Parameters["@cost_code"].Value = InputTable.Rows[i][strCostCodeColumn].ToString().Trim();
                                    cmd.Parameters["@pay_period"].Value = InputTable.Rows[i]["pay_period"].ToString().Trim();
                                    cmd.Parameters["@work_units"].Value = InputTable.Rows[i][strWorkUnitsColumn].ToString().Trim();
                                    switch (InputTable.Rows[i]["scale_rate"].ToString())
                                    {
                                        case "1":
                                            cmd.Parameters["@num_100_hrs"].Value = InputTable.Rows[i][strWorkUnitsColumn].ToString().Trim();
                                            cmd.Parameters["@num_150_hrs"].Value = "0";
                                            cmd.Parameters["@num_200_hrs"].Value = "0";
                                            cmd.Parameters["@num_oth_hrs"].Value = "0";
                                            cmd.Parameters["@oth_multiplier"].Value = "0";
                                            break;
                                        case "1.5":
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@num_150_hrs"].Value = InputTable.Rows[i][strWorkUnitsColumn].ToString().Trim();
                                            cmd.Parameters["@num_200_hrs"].Value = "0";
                                            cmd.Parameters["@num_oth_hrs"].Value = "0";
                                            cmd.Parameters["@oth_multiplier"].Value = "0";
                                            break;
                                        case "2":
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@num_150_hrs"].Value = "0";
                                            cmd.Parameters["@num_200_hrs"].Value = InputTable.Rows[i][strWorkUnitsColumn].ToString().Trim();
                                            cmd.Parameters["@num_oth_hrs"].Value = "0";
                                            cmd.Parameters["@oth_multiplier"].Value = "0";
                                            break;
                                        default:
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@num_150_hrs"].Value = "0";
                                            cmd.Parameters["@num_200_hrs"].Value = "0";
                                            cmd.Parameters["@num_oth_hrs"].Value = InputTable.Rows[i][strWorkUnitsColumn].ToString().Trim();
                                            cmd.Parameters["@oth_multiplier"].Value = InputTable.Rows[i]["scale_rate"].ToString().Trim();
                                            break;
                                    }
                                    switch (strAmountField)
                                    {
                                        case "Amount":
                                            break;
                                        case "Per Diem - Non Taxable":
                                        case "PerDiemNon":
                                            cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@per_diem_amount"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            cmd.Parameters["@is_deduction"].Value = 1;
                                            cmd.Parameters["@earnings_code"].Value = "194";

                                            cmd.Parameters["@work_city"].Value = dtProjectLocation.Rows[0]["city"].ToString();
                                            cmd.Parameters["@work_state"].Value = dtProjectLocation.Rows[0]["state"].ToString();
                                            cmd.Parameters["@work_zip"].Value = dtProjectLocation.Rows[0]["zip"].ToString().PadRight(10).Substring(0, 10);
                                            cmd.Parameters["@work_country"].Value = dtProjectLocation.Rows[0]["country"].ToString();

                                            break;
                                        case "Per Diem-Taxable":
                                        case "PerDiemTax":
                                            cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@per_diem_amount"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            cmd.Parameters["@is_deduction"].Value = 1;
                                            cmd.Parameters["@earnings_code"].Value = "193";

                                            cmd.Parameters["@work_city"].Value = dtProjectLocation.Rows[0]["city"].ToString();
                                            cmd.Parameters["@work_state"].Value = dtProjectLocation.Rows[0]["state"].ToString();
                                            cmd.Parameters["@work_zip"].Value = dtProjectLocation.Rows[0]["zip"].ToString().PadRight(10).Substring(0, 10);
                                            cmd.Parameters["@work_country"].Value = dtProjectLocation.Rows[0]["country"].ToString();

                                            break;
                                        case "Advance":
                                            cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            cmd.Parameters["@is_deduction"].Value = 1;
                                            cmd.Parameters["@earnings_code"].Value = "ADV";
                                            break;
                                        case "Per-Diem Advance":
                                        case "PerDiemAdvance":
                                            cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            cmd.Parameters["@work_city"].Value = dtProjectLocation.Rows[0]["city"].ToString();
                                            cmd.Parameters["@work_state"].Value = dtProjectLocation.Rows[0]["state"].ToString();
                                            cmd.Parameters["@work_zip"].Value = dtProjectLocation.Rows[0]["zip"].ToString().PadRight(10).Substring(0, 10);
                                            cmd.Parameters["@work_country"].Value = dtProjectLocation.Rows[0]["country"].ToString();
                                            cmd.Parameters["@is_deduction"].Value = 1;
                                            cmd.Parameters["@earnings_code"].Value = "PD";
                                            break;
                                        case "Misc Deductions":
                                        case "MiscDeductions":
                                            cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            cmd.Parameters["@is_deduction"].Value = 1;
                                            cmd.Parameters["@earnings_code"].Value = "MISC";
                                            break;
                                        case "Reimbursement":
                                        case "Reimb":
                                            cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            cmd.Parameters["@is_deduction"].Value = 2;
                                            cmd.Parameters["@earnings_code"].Value = "70";
                                            break;
                                        case "401K":
                                            cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strAmountField].ToString().Trim();
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            cmd.Parameters["@is_deduction"].Value = 1;
                                            cmd.Parameters["@earnings_code"].Value = "401FB";
                                            break;
                                    }
                                    cmd.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                    cmd.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                    cmd.Parameters["@update_user"].Value = nCapsPayUserId;
                                    cmd.Parameters["@id_contract"].Value = InputTable.Rows[i]["idContract"].ToString().Trim();
                                    cmd.Parameters["@update_count"].Value = 0;
                                    cmd.Parameters["@Is_Deleted"].Value = 0;
                                    cmd.Prepare();
                                    //System.Console.WriteLine(cmd.CommandText);
                                    cmd.ExecuteNonQuery();
                                }
                            }
                        }
                    } // end for loop
                    cmd.Dispose();
                }
            }
            WriteConnection.Close();
            WriteConnection.Dispose();
            SetLocationUsingWorkZip();
            //                this.Text = oCaption;
            //            }
        }


        private void SetLocationUsingWorkZip()
        {
            /* MySQL syntax
            String strUpdateQuery = "UPDATE vi_interface_timecard vt " +
                                    "    JOIN su_location l ON vt.work_zip = l.zip " +
                                    "        AND vt.Deleted = 0  " +
                                    "        AND l.Deleted = 0  " +
                                    "    SET vt.work_country = l.country, " +
                                    "        vt.work_city = l.city, " +
                                    "        vt.work_state = COALESCE(l.state, l.loc_state, l.loc_code) " +
                                    "    WHERE vt.idinterface_batch = " +  this.BatchId + "  ";
            String strChangePayTypeQuery = "UPDATE vi_interface_timecard vt SET vt.earnings_code = 'CAN'  " +
                                    "    WHERE vt.idinterface_batch = " + this.BatchId + " AND  vt.work_country = 'CA'  ";
            */
            String strUpdateQuery = "UPDATE vi_interface_timecard " +
                                    "    SET vi_interface_timecard.work_country = l.country, " +
                                    "        vi_interface_timecard.work_city = l.city, " +
                                    "        vi_interface_timecard.work_state = COALESCE(l.state, l.loc_state, l.loc_code) " +
                                    "    FROM vi_interface_timecard vt " + 
                                    "    JOIN su_location l ON vt.work_zip = l.zip " +
                                    "        AND vt.Deleted = 0  " +
                                    "        AND l.Deleted = 0  " +
                                    "    WHERE vt.idinterface_batch = " + this.BatchId + "  ";
            String strChangePayTypeQuery = "UPDATE vi_interface_timecard SET earnings_code = 'CAN'  " +
                                    "    WHERE idinterface_batch = " + this.BatchId + " AND  work_country = 'CA'  ";


            if (SchemaFormat.Equals("Column_Name_Id"))
            {

                strUpdateQuery = "UPDATE CapsPay.vi_interface_timecard " +
                                        "    SET vi_interface_timecard.work_country = l.country, " +
                                        "        vi_interface_timecard.work_city = l.city, " +
                                        "        vi_interface_timecard.work_state = COALESCE(l.state, l.loc_state, l.loc_code) " +
                                        "    FROM CapsPay.vi_interface_timecard vt " +
                                        "    JOIN CapsPay.su_location l ON vt.work_zip = l.zip " +
                                        "        AND vt.Is_Deleted = 0  " +
                                        "        AND l.Is_Deleted = 0  " +
                                        "    WHERE vt.Interface_Batch_Id = " + this.BatchId + "  ";
                strChangePayTypeQuery = "UPDATE CapsPay.vi_interface_timecard SET earnings_code = 'CAN'  " +
                                        "    WHERE interface_batch_id = " + this.BatchId + " AND  work_country = 'CA'  ";

            }
                


            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
            if (this.WriteServer.Trim().Length == 0)
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
            }
            else
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
            }

            WriteConnection.Open();
            if (WriteConnection.State == ConnectionState.Open)
            {
               System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = WriteConnection;
                cmd.CommandText = strUpdateQuery;
                cmd.ExecuteNonQuery();
                cmd.CommandText = strChangePayTypeQuery;
                cmd.ExecuteNonQuery();
                cmd.Connection.Close();
                cmd.Dispose();
            }
            WriteConnection.Close();
        }





/* 2014-04-17: old code is below
  
 
        public void CreateTimecardUploadFialk(object sender, EventArgs e)
        {
            //            if (rbtnEmployees.Checked.Equals(true))
            //            {
            //                this.PostEmployeesToCapsPay();
            //            }
            //            else
            //            {
            String strBatchId = CreateCapsPayBatchHeaderRecord("Timecard Upload Music Tour");
            DateTime dWorkStart;
            Boolean bCameraExtraBump = false;
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
            if (this.WriteServer.Trim().Length == 0)
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
            }
            else
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
            }

            WriteConnection.Open();

            if (WriteConnection.State == ConnectionState.Open)
            {
                // System.Console.WriteLine("connection open\n");
                if (InputTable.Rows.Count > 0)
                {
                   System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                    cmd.Connection = WriteConnection;
                    cmd.CommandText = "INSERT INTO vi_interface_timecard (idCAPSCSVInterface_batch, " +
                    "work_address_1, " +
                    "work_city, work_state, work_zip, work_country, work_start_date, " +
                    "ssn, work_department, work_division, project_gl, job_gl, " +
                    "union_code, earnings_code, performance_type, contract_name, " +
                    "worker_comp_type, paid_rate, scale_rate, cost_code, pay_period, " +
                    "work_units, num_100_hrs, num_150_hrs, num_200_hrs, num_oth_hrs, " +
                    "oth_multiplier, create_datetime, update_datetime, update_user, id_contract) " +
                    "VALUES (@idCAPSCSVInterface_batch, " +
                    "@work_address_1, " +
                    "@work_city, @work_state, @work_zip, @work_country, @work_start_date, " +
                    "@ssn, @work_department, @work_division, @project_gl, @job_gl, " +
                    "@union_code, @earnings_code, @performance_type, @contract_name, " +
                    "@worker_comp_type, @paid_rate, @scale_rate, @cost_code, @pay_period, " +
                    "@work_units, @num_100_hrs, @num_150_hrs, @num_200_hrs, @num_oth_hrs, " +
                    "@oth_multiplier, @create_datetime, @update_datetime, @update_user, @id_contract) ";

                    cmd.Parameters.Add("@idCAPSCSVInterface_batch", System.Data.SqlDbType.BigInt);
                    cmd.Parameters.Add("@work_address_1", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_city", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_state", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_zip", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_country", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_start_date", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_department", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_division", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@project_gl", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@job_gl", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@union_code", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@earnings_code", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@performance_type", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@contract_name", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@worker_comp_type", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@paid_rate", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@scale_rate", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@cost_code", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@pay_period", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@work_units", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@num_100_hrs", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@num_150_hrs", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@num_200_hrs", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@num_oth_hrs", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@oth_multiplier", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@create_datetime", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@update_datetime", System.Data.SqlDbType.VarChar);
                    cmd.Parameters.Add("@update_user", System.Data.SqlDbType.Int);
                    cmd.Parameters.Add("@id_contract", System.Data.SqlDbType.BigInt);
                    cmd.Prepare();
                    // char[] delimiterChars = { ' ', ',', '.', ':', '\t' };
                    char[] delimiterChars = { '+', '\t' };
                    int nHoursIndex = 0;
                    Decimal nAmount = 0M;
                    Decimal nRate = 0M;
                    Decimal nScaleRate = 0M;
                    String strScaleRate = String.Empty;
                    String strPayType = String.Empty;
                    Decimal nHours = 0M;
                    for (int i = 0; i < InputTable.Rows.Count; i++)
                    {


                        // ///////////////////////////////////////////////////////////////////////////////////
                        // 2013-11-18: turnaound pay type hack
                        // ///////////////////////////////////////////////////////////////////////////////////

                        if (InputTable.Rows[i]["trnaround"].ToString().Trim().Length > 0)
                        {
                            try
                            {
                                strPayType = "198";
                                nScaleRate = 2.0M;
                                strScaleRate = "2.0";
                                nAmount = Convert.ToDecimal(InputTable.Rows[i]["trnaround"].ToString());
                                nRate = nAmount / (nScaleRate);
                            }
                            catch (Exception ex9)
                            {
                                nHours = 0M;
                                nScaleRate = 1.0M;
                                nAmount = 0M;
                                nRate = 0M;
                            }

                            if (nAmount != 0M)
                            {
                                //this.Text = "Importing: " + (i + 1).ToString() + " of " + InputTable.Rows.Count.ToString() + " timecards";
                                //this.Refresh();
                                //Application.DoEvents();
                                cmd.Parameters["@idInterface_batch"].Value = this.BatchId;
                                if (InputTable.Rows[i]["WorkState"].ToString().Equals("HS"))
                                {
                                    cmd.Parameters["@work_address_1"].Value = InputTable.Rows[i]["home_address_1"].ToString();
                                    //cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                    cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                    //cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["home_zip"].ToString().PadRight(5).Substring(0, 5);
                                    //cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["home_country"].ToString();


                                    cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["project_state"].ToString();
                                    //cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                    cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["project_zip"].ToString().PadRight(5).Substring(0, 5);
                                    cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["project_country"].ToString();


                                }
                                else
                                {
                                    cmd.Parameters["@work_address_1"].Value = " ";
                                    cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["WorkState"].ToString();
                                    cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["WorkCity"].ToString();
                                    cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["WorkZip"].ToString().PadRight(5).Substring(0, 5);
                                    cmd.Parameters["@work_country"].Value = "US";
                                }
                                dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["work_start_date"].ToString());
                                cmd.Parameters["@work_start_date"].Value = dWorkStart.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@ssn"].Value = InputTable.Rows[i]["SSN"].ToString().Replace("-", "").Trim();
                                cmd.Parameters["@work_department"].Value = String.Empty;
                                cmd.Parameters["@work_division"].Value = String.Empty;
                                cmd.Parameters["@project_gl"].Value = String.Empty;
                                cmd.Parameters["@job_gl"].Value = String.Empty;
                                String strUnionField = String.Empty;
                                if (InputTable.Columns.Contains("union"))
                                    strUnionField = "union";
                                else if (InputTable.Columns.Contains("union_code"))
                                    strUnionField = "union_code";
                                else if (InputTable.Columns.Contains("union_id"))
                                    strUnionField = "union_id";
                                else
                                    strUnionField = "cunionno";
                                if (InputTable.Rows[i][strUnionField].ToString().Trim().Length == 0) cmd.Parameters["@union_code"].Value = "NON";
                                else cmd.Parameters["@union_code"].Value = InputTable.Rows[i][strUnionField].ToString().Trim();

                                cmd.Parameters["@earnings_code"].Value = strPayType;
                                cmd.Parameters["@performance_type"].Value = InputTable.Rows[i]["performance_type"].ToString().Trim();
                                cmd.Parameters["@contract_name"].Value = InputTable.Rows[i]["contract_name"].ToString().Trim();
                                cmd.Parameters["@worker_comp_type"].Value = InputTable.Rows[i]["worker_comp_type"].ToString().Trim();
                                
// update int_barry2 set camextra = 50,[str] = [str]-50 where [str] > 368.88 and cperftype = 'CAMR' and cconttype IN ('BAR', 'BAR2') and userid = @suserid;
//update int_barry2 set camextra = 50,[str] = [str]-50 where [str] > 309.28 and cperftype = 'CAMR' and cconttype IN ('BAR3') and userid = @suserid;
                                
                                cmd.Parameters["@paid_rate"].Value = nRate;
                                cmd.Parameters["@scale_rate"].Value = nScaleRate;
                                cmd.Parameters["@cost_code"].Value = InputTable.Rows[i]["cost_code"].ToString().Trim();
                                cmd.Parameters["@pay_period"].Value = InputTable.Rows[i]["pay_period"].ToString().Trim();
                                cmd.Parameters["@work_units"].Value = 1.0;
                                switch (strScaleRate)
                                {
                                    case "1.0":
                                        cmd.Parameters["@num_100_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    case "1.5":
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    case "2.0":
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "1";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    default:
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@oth_multiplier"].Value = "1";
                                        break;
                                }
                                cmd.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@update_user"].Value = nCapsPayUserId;
                                cmd.Parameters["@id_contract"].Value = InputTable.Rows[i]["idContract"].ToString().Trim();
                                cmd.Prepare();
                                //System.Console.WriteLine(cmd.CommandText);
                                cmd.ExecuteNonQuery();
                            }
                        }
                        // ///////////////////////////////////////////////////////////////////////////////////////






                        String strAllHours = InputTable.Rows[i]["hrs worked"].ToString();
                        String[] strTokens = strAllHours.Split(delimiterChars);
                        nHoursIndex = 0;
                        foreach (String strHours in strTokens)
                        {
                            nHoursIndex++;
                            // 1 to 3 apply:  4 should never happen as users are not keying this in
                            // 1 = 8 hr rate
                            // 2 = ot rate
                            // 3 = mp rate
                            // 4 = trnaround
                            
                            try
                            {
                                bCameraExtraBump = false;
                                nHours = Convert.ToDecimal(strHours);
                                switch (nHoursIndex)
                                {
                                    case 1:
                                        strPayType = "10";
                                        nScaleRate = 1.0M;
                                        strScaleRate = "1.0";
                                        bCameraExtraBump = false;
                                        nAmount = Convert.ToDecimal(InputTable.Rows[i]["8 hr rate"].ToString());
                                        if (
                                            (nAmount > 368.88M) &&
                                            (InputTable.Rows[i]["performance_type"].ToString().Trim().Equals("CAMR")) &&
                                            (
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR")) ||
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR2"))
                                             )
                                            )
                                        {
                                            bCameraExtraBump = true;
                                            nAmount = nAmount - 50M;
                                        }
                                      


                                        if (
                                            (nAmount > 309.28M) &&
                                            (InputTable.Rows[i]["performance_type"].ToString().Trim().Equals("CAMR")) &&
                                            (
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR3")) ||
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR3"))
                                             )
                                            )
                                        {
                                            bCameraExtraBump = true;
                                            nAmount = nAmount - 50M;
                                        }

                                    
                                    //    update int_barry2 set camextra = 50,[str] = [str]-50 where [str] > 368.88 and cperftype = 'CAMR' and cconttype IN ('BAR', 'BAR2') and userid = @suserid;
                                    //    update int_barry2 set camextra = 50,[str] = [str]-50 where [str] > 309.28 and cperftype = 'CAMR' and cconttype IN ('BAR3') and userid = @suserid;
                                    //    set @paytype = '191';
                                        

                                        nRate = nAmount / (nHours * nScaleRate);
                                        break;
                                    case 2:
                                        strPayType = "15";
                                        nScaleRate = 1.5M;
                                        strScaleRate = "1.5";
                                        nAmount = Convert.ToDecimal(InputTable.Rows[i]["ot rate"].ToString());
                                        nRate = nAmount / (nHours * nScaleRate);
                                        break;
                                    case 3:
                                        strPayType = "323";
                                        nScaleRate = 1.0M;
                                        strScaleRate = "1.0";
                                        nAmount = Convert.ToDecimal(InputTable.Rows[i]["mp rate"].ToString());
                                        nRate = nAmount / (nHours * nScaleRate);
                                        break;
                                    default:
                                        nScaleRate = 1.0M;
                                        strScaleRate = "1.0";
                                        strPayType = "10";
                                        nAmount = Convert.ToDecimal(InputTable.Rows[i]["trnaround"].ToString());
                                        break;
                                }
                            }
                            catch (Exception ex9)
                            {
                                nHours = 0M;
                                nScaleRate = 1.0M;
                                nAmount = 0M;
                                nRate = 0M;
                            }


                            if (nAmount != 0M)
                            {
                                //this.Text = "Importing: " + (i + 1).ToString() + " of " + InputTable.Rows.Count.ToString() + " timecards";
                                //this.Refresh();
                                //Application.DoEvents();
                                cmd.Parameters["@idInterface_batch"].Value = this.BatchId;
                                if (InputTable.Rows[i]["WorkState"].ToString().Equals("HS"))
                                {
                                    cmd.Parameters["@work_address_1"].Value = InputTable.Rows[i]["home_address_1"].ToString();
                                    //cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                    cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                    //cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["home_zip"].ToString().PadRight(5).Substring(0, 5);
                                    //cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["home_country"].ToString();


                                    cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["project_state"].ToString();
                                    //cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                    cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["project_zip"].ToString().PadRight(5).Substring(0, 5);
                                    cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["project_country"].ToString();


                                }
                                else
                                {
                                    cmd.Parameters["@work_address_1"].Value = " ";
                                    cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["WorkState"].ToString();
                                    cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["WorkCity"].ToString();
                                    cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["WorkZip"].ToString().PadRight(5).Substring(0, 5);
                                    cmd.Parameters["@work_country"].Value = "US";
                                }
                                dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["work_start_date"].ToString());
                                cmd.Parameters["@work_start_date"].Value = dWorkStart.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@ssn"].Value = InputTable.Rows[i]["SSN"].ToString().Replace("-", "").Trim();
                                cmd.Parameters["@work_department"].Value = String.Empty;
                                cmd.Parameters["@work_division"].Value = String.Empty;
                                cmd.Parameters["@project_gl"].Value = String.Empty;
                                cmd.Parameters["@job_gl"].Value = String.Empty;
                                String strUnionField = String.Empty;
                                if (InputTable.Columns.Contains("union"))
                                    strUnionField = "union";
                                else if (InputTable.Columns.Contains("union_code"))
                                    strUnionField = "union_code";
                                else if (InputTable.Columns.Contains("union_id"))
                                    strUnionField = "union_id";
                                else
                                    strUnionField = "cunionno";
                                if (InputTable.Rows[i][strUnionField].ToString().Trim().Length == 0) cmd.Parameters["@union_code"].Value = "NON";
                                else cmd.Parameters["@union_code"].Value = InputTable.Rows[i][strUnionField].ToString().Trim();

                                cmd.Parameters["@earnings_code"].Value = strPayType;
                                cmd.Parameters["@performance_type"].Value = InputTable.Rows[i]["performance_type"].ToString().Trim();
                                cmd.Parameters["@contract_name"].Value = InputTable.Rows[i]["contract_name"].ToString().Trim();
                                cmd.Parameters["@worker_comp_type"].Value = InputTable.Rows[i]["worker_comp_type"].ToString().Trim();
                                cmd.Parameters["@paid_rate"].Value = nRate;
                                cmd.Parameters["@scale_rate"].Value = nScaleRate;
                                cmd.Parameters["@cost_code"].Value = InputTable.Rows[i]["cost_code"].ToString().Trim();
                                cmd.Parameters["@pay_period"].Value = InputTable.Rows[i]["pay_period"].ToString().Trim();
                                cmd.Parameters["@work_units"].Value = nHours;
                                switch (strScaleRate)
                                {
                                    case "1.0":
                                        cmd.Parameters["@num_100_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    case "1.5":
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    case "2.0":
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    default:
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@oth_multiplier"].Value = "1";
                                        break;
                                }
                                cmd.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@update_user"].Value = nCapsPayUserId;
                                cmd.Parameters["@id_contract"].Value = InputTable.Rows[i]["idContract"].ToString().Trim();
                                cmd.Prepare();
                                //System.Console.Writeline(cmd.CommandText);
                                cmd.ExecuteNonQuery();
                                if (bCameraExtraBump)
                                {
                                    cmd.Parameters["@earnings_code"].Value = "191";
                                    cmd.Parameters["@paid_rate"].Value = 50;
                                    cmd.Parameters["@scale_rate"].Value = 1.0;
                                    cmd.Parameters["@work_units"].Value = 1.0;
                                    cmd.Parameters["@num_100_hrs"].Value = 1.0;
                                    cmd.Parameters["@num_150_hrs"].Value = 0;
                                    cmd.Parameters["@num_200_hrs"].Value = 0;
                                    cmd.Parameters["@num_oth_hrs"].Value = 0;
                                    cmd.Parameters["@oth_multiplier"].Value = "0";
                                    cmd.Prepare();
                                    cmd.ExecuteNonQuery();
                                }
                            }
                        }
                    }
                    cmd.Dispose();
                }
            }
            WriteConnection.Close();
            WriteConnection.Dispose();
            //                this.Text = oCaption;
            //            }
        }

*/

/* 2015-06-09: more old barry fialk

        public void CreateTimecardUploadFialk(object sender, EventArgs e)
        {
            //            if (rbtnEmployees.Checked.Equals(true))
            //            {
            //                this.PostEmployeesToCapsPay();
            //            }
            //            else
            //            {
            String strBatchId = CreateCapsPayBatchHeaderRecord("Timecard Upload Music Tour");
            DateTime dWorkStart;
            Boolean bCameraExtraBump = false;
            int nCapsPayUserId = GetCapsPayUserId();
            // Interface.Properties.Settings appSettings = new Interface.Properties.Settings();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
            if (this.WriteServer.Trim().Length == 0)
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
            }
            else
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
            }

            WriteConnection.Open();

            if (WriteConnection.State == ConnectionState.Open)
            {
                // System.Console.WriteLine("connection open\n");
                if (InputTable.Rows.Count > 0)
                {
                   System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                    cmd.Connection = WriteConnection;
                    cmd.CommandText = "INSERT INTO vi_interface_timecard (idinterface_batch, " +
                    "work_address_1, " +
                    "work_city, work_state, work_zip, work_country, work_start_date, " +
                    "ssn, work_department, work_division, project_gl, job_gl, " +
                    "union_code, earnings_code, performance_type, contract_name, " +
                    "worker_comp_type, paid_rate, scale_rate, cost_code, pay_period, " +
                    "work_units, num_100_hrs, num_150_hrs, num_200_hrs, num_oth_hrs, " +
                    "oth_multiplier, create_datetime, update_datetime, update_user, id_contract) " +
                    "VALUES (@idinterface_batch, " +
                    "@work_address_1, " +
                    "@work_city, @work_state, @work_zip, @work_country, @work_start_date, " +
                    "@ssn, @work_department, @work_division, @project_gl, @job_gl, " +
                    "@union_code, @earnings_code, @performance_type, @contract_name, " +
                    "@worker_comp_type, @paid_rate, @scale_rate, @cost_code, @pay_period, " +
                    "@work_units, @num_100_hrs, @num_150_hrs, @num_200_hrs, @num_oth_hrs, " +
                    "@oth_multiplier, @create_datetime, @update_datetime, @update_user, @id_contract) ";

                    cmd.Parameters.Add("@idinterface_batch", System.Data.SqlDbType.BigInt);
                    cmd.Parameters.Add("@work_address_1", System.Data.SqlDbType.VarChar, 40);
                    cmd.Parameters.Add("@work_city", System.Data.SqlDbType.VarChar, 30);
                    cmd.Parameters.Add("@work_state", System.Data.SqlDbType.VarChar, 2);
                    cmd.Parameters.Add("@work_zip", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@work_country", System.Data.SqlDbType.VarChar, 3);
                    cmd.Parameters.Add("@work_start_date", System.Data.SqlDbType.DateTime);
                    cmd.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar, 11);
                    cmd.Parameters.Add("@work_department", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@work_division", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@project_gl", System.Data.SqlDbType.VarChar, 12);
                    cmd.Parameters.Add("@job_gl", System.Data.SqlDbType.VarChar, 12);
                    cmd.Parameters.Add("@union_code", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@earnings_code", System.Data.SqlDbType.VarChar, 40);
                    cmd.Parameters.Add("@performance_type", System.Data.SqlDbType.VarChar, 20);
                    cmd.Parameters.Add("@contract_name", System.Data.SqlDbType.VarChar, 128);
                    cmd.Parameters.Add("@worker_comp_type", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@paid_rate", System.Data.SqlDbType.Decimal, 16);
                    cmd.Parameters["@paid_rate"].Precision = 16;
                    cmd.Parameters["@paid_rate"].Scale = 4;

                    cmd.Parameters.Add("@scale_rate", System.Data.SqlDbType.Decimal, 16);
                    cmd.Parameters["@scale_rate"].Precision = 16;
                    cmd.Parameters["@scale_rate"].Scale = 4;

                    cmd.Parameters.Add("@cost_code", System.Data.SqlDbType.VarChar, 20);
                    cmd.Parameters.Add("@pay_period", System.Data.SqlDbType.VarChar, 2);

                    cmd.Parameters.Add("@work_units", System.Data.SqlDbType.Decimal, 16);
                    cmd.Parameters["@work_units"].Precision = 16;
                    cmd.Parameters["@work_units"].Scale = 4;

                    cmd.Parameters.Add("@num_100_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_100_hrs"].Precision = 5;
                    cmd.Parameters["@num_100_hrs"].Scale = 2;

                    cmd.Parameters.Add("@num_150_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_150_hrs"].Precision = 5;
                    cmd.Parameters["@num_150_hrs"].Scale = 2;

                    cmd.Parameters.Add("@num_200_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_200_hrs"].Precision = 5;
                    cmd.Parameters["@num_200_hrs"].Scale = 2;

                    cmd.Parameters.Add("@num_oth_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_oth_hrs"].Precision = 5;
                    cmd.Parameters["@num_oth_hrs"].Scale = 2;

                    cmd.Parameters.Add("@oth_multiplier", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@oth_multiplier"].Precision = 5;
                    cmd.Parameters["@oth_multiplier"].Scale = 2;

                    cmd.Parameters.Add("@create_datetime", System.Data.SqlDbType.DateTime);
                    cmd.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime);
                    cmd.Parameters.Add("@update_user", System.Data.SqlDbType.Int);
                    cmd.Parameters.Add("@id_contract", System.Data.SqlDbType.BigInt);
                    cmd.Prepare();
                    // char[] delimiterChars = { ' ', ',', '.', ':', '\t' };
                    char[] delimiterChars = { '+', '\t' };
                    int nHoursIndex = 0;
                    Decimal nAmount = 0M;
                    Decimal nRate = 0M;
                    Decimal nScaleRate = 0M;
                    String strScaleRate = String.Empty;
                    String strPayType = String.Empty;
                    Decimal nHours = 0M;
                    for (int i = 0; i < InputTable.Rows.Count; i++)
                    {


                        // ///////////////////////////////////////////////////////////////////////////////////
                        // 2013-11-18: turnaound pay type hack
                        // ///////////////////////////////////////////////////////////////////////////////////

                        if (InputTable.Rows[i]["trnaround"].ToString().Trim().Length > 0)
                        {
                            try
                            {
                                strPayType = "198";
                                nScaleRate = 2.0M;
                                strScaleRate = "2.0";
                                nAmount = Convert.ToDecimal(InputTable.Rows[i]["trnaround"].ToString());
                                nRate = nAmount / (nScaleRate);
                            }
                            catch (Exception ex9)
                            {
                                nHours = 0M;
                                nScaleRate = 1.0M;
                                nAmount = 0M;
                                nRate = 0M;
                            }

                            if (nAmount != 0M)
                            {
                                //this.Text = "Importing: " + (i + 1).ToString() + " of " + InputTable.Rows.Count.ToString() + " timecards";
                                //this.Refresh();
                                //Application.DoEvents();
                                cmd.Parameters["@idinterface_batch"].Value = this.BatchId;
                                if (InputTable.Rows[i]["WorkState"].ToString().Equals("HS"))
                                {
                                    cmd.Parameters["@work_address_1"].Value = InputTable.Rows[i]["home_address_1"].ToString();
                                    //cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                    cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                    //cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["home_zip"].ToString().PadRight(5).Substring(0, 5);
                                    //cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["home_country"].ToString();


                                    // cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["project_state"].ToString();
                                    cmd.Parameters["@work_state"].Value = this.ProjectLocation;
                                    //cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                    cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["project_zip"].ToString().PadRight(10).Substring(0, 10);
                                    cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["project_country"].ToString();


                                }
                                else
                                {
                                    cmd.Parameters["@work_address_1"].Value = " ";
                                    // cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["WorkState"].ToString();
                                    cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["loc_code"].ToString();
                                    cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["WorkCity"].ToString();
                                    cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["WorkZip"].ToString().PadRight(10).Substring(0, 10);
                                    cmd.Parameters["@work_country"].Value = "US";
                                }
                                dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["work_start_date"].ToString());
                                cmd.Parameters["@work_start_date"].Value = dWorkStart.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@ssn"].Value = InputTable.Rows[i]["SSN"].ToString().Replace("-", "").Trim();
                                cmd.Parameters["@work_department"].Value = String.Empty;
                                cmd.Parameters["@work_division"].Value = String.Empty;
                                cmd.Parameters["@project_gl"].Value = String.Empty;
                                cmd.Parameters["@job_gl"].Value = String.Empty;
                                cmd.Parameters["@union_code"].Value = InputTable.Rows[i]["union_id"].ToString().Trim();
                                cmd.Parameters["@earnings_code"].Value = strPayType;
                                cmd.Parameters["@performance_type"].Value = InputTable.Rows[i]["performance_type"].ToString().Trim();
                                cmd.Parameters["@contract_name"].Value = InputTable.Rows[i]["contract_name"].ToString().Trim();
                                cmd.Parameters["@worker_comp_type"].Value = InputTable.Rows[i]["worker_comp_type"].ToString().Trim();
                                
// update int_barry2 set camextra = 50,[str] = [str]-50 where [str] > 368.88 and cperftype = 'CAMR' and cconttype IN ('BAR', 'BAR2') and userid = @suserid;
// update int_barry2 set camextra = 50,[str] = [str]-50 where [str] > 309.28 and cperftype = 'CAMR' and cconttype IN ('BAR3') and userid = @suserid;
                                
                                cmd.Parameters["@paid_rate"].Value = nRate;
                                cmd.Parameters["@scale_rate"].Value = nScaleRate;
                                cmd.Parameters["@cost_code"].Value = InputTable.Rows[i]["cost_code"].ToString().Trim();
                                cmd.Parameters["@pay_period"].Value = InputTable.Rows[i]["pay_period"].ToString().Trim();
                                cmd.Parameters["@work_units"].Value = 1.0;
                                switch (strScaleRate)
                                {
                                    case "1.0":
                                        cmd.Parameters["@num_100_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    case "1.5":
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    case "2.0":
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "1";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    default:
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@oth_multiplier"].Value = "1";
                                        break;
                                }
                                cmd.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@update_user"].Value = nCapsPayUserId;
                                cmd.Parameters["@id_contract"].Value = InputTable.Rows[i]["idContract"].ToString().Trim();
                                cmd.Prepare();
                                //System.Console.WriteLine(cmd.CommandText);
                                cmd.ExecuteNonQuery();
                            }
                        }
                        // ///////////////////////////////////////////////////////////////////////////////////////






                        String strAllHours = InputTable.Rows[i]["hrs worked"].ToString();
                        String[] strTokens = strAllHours.Split(delimiterChars);
                        nHoursIndex = 0;
                        foreach (String strHours in strTokens)
                        {
                            nHoursIndex++;
                            // 1 to 3 apply:  4 should never happen as users are not keying this in
                            // 1 = 8 hr rate
                            // 2 = ot rate
                            // 3 = mp rate
                            // 4 = trnaround

                            try
                            {
                                bCameraExtraBump = false;
                                nHours = Convert.ToDecimal(strHours);
                                switch (nHoursIndex)
                                {
                                    case 1:
                                        strPayType = "10";
                                        nScaleRate = 1.0M;
                                        strScaleRate = "1.0";
                                        bCameraExtraBump = false;
                                        nAmount = Convert.ToDecimal(InputTable.Rows[i]["8 hr rate"].ToString());
                                        if (
                                            (nAmount > 368.88M) &&
                                            (InputTable.Rows[i]["performance_type"].ToString().Trim().Equals("CAMR")) &&
                                            (
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR")) ||
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR2"))
                                             )
                                            )
                                        {
                                            bCameraExtraBump = true;
                                            nAmount = nAmount - 50M;
                                        }



                                        if (
                                            (nAmount > 309.28M) &&
                                            (InputTable.Rows[i]["performance_type"].ToString().Trim().Equals("CAMR")) &&
                                            (
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR3")) ||
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR3"))
                                             )
                                            )
                                        {
                                            bCameraExtraBump = true;
                                            nAmount = nAmount - 50M;
                                        }

                                       
                                       //     update int_barry2 set camextra = 50,[str] = [str]-50 where [str] > 368.88 and cperftype = 'CAMR' and cconttype IN ('BAR', 'BAR2') and userid = @suserid;
                                       //     update int_barry2 set camextra = 50,[str] = [str]-50 where [str] > 309.28 and cperftype = 'CAMR' and cconttype IN ('BAR3') and userid = @suserid;
                                       //     set @paytype = '191';
                                            

                                        nRate = nAmount / (nHours * nScaleRate);
                                        break;
                                    case 2:
                                        strPayType = "15";
                                        nScaleRate = 1.5M;
                                        strScaleRate = "1.5";
                                        nAmount = Convert.ToDecimal(InputTable.Rows[i]["ot rate"].ToString());
                                        nRate = nAmount / (nHours * nScaleRate);
                                        break;
                                    case 3:
                                        strPayType = "323";
                                        nScaleRate = 1.0M;
                                        strScaleRate = "1.0";
                                        nAmount = Convert.ToDecimal(InputTable.Rows[i]["mp rate"].ToString());
                                        nRate = nAmount / (nHours * nScaleRate);
                                        break;
                                    default:
                                        nScaleRate = 1.0M;
                                        strScaleRate = "1.0";
                                        strPayType = "10";
                                        nAmount = Convert.ToDecimal(InputTable.Rows[i]["trnaround"].ToString());
                                        break;
                                }
                            }
                            catch (Exception ex9)
                            {
                                nHours = 0M;
                                nScaleRate = 1.0M;
                                nAmount = 0M;
                                nRate = 0M;
                            }


                            if (nAmount != 0M)
                            {
                                //this.Text = "Importing: " + (i + 1).ToString() + " of " + InputTable.Rows.Count.ToString() + " timecards";
                                //this.Refresh();
                                //Application.DoEvents();
                                cmd.Parameters["@idinterface_batch"].Value = this.BatchId;
                                if (InputTable.Rows[i]["WorkState"].ToString().Equals("HS"))
                                {
                                    cmd.Parameters["@work_address_1"].Value = InputTable.Rows[i]["home_address_1"].ToString();
                                    //cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                    cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                    //cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["home_zip"].ToString().PadRight(5).Substring(0, 5);
                                    //cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["home_country"].ToString();


                                    // cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["project_state"].ToString();
                                    cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["loc_code"].ToString();
                                    //cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                    cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["project_zip"].ToString().PadRight(10).Substring(0, 10);
                                    cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["project_country"].ToString();


                                }
                                else
                                {
                                    cmd.Parameters["@work_address_1"].Value = " ";
                                    // cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["WorkState"].ToString();
                                    cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["loc_code"].ToString();
                                    cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["WorkCity"].ToString();
                                    cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["WorkZip"].ToString().PadRight(10).Substring(0, 10);
                                    cmd.Parameters["@work_country"].Value = "US";
                                }
                                dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["work_start_date"].ToString());
                                cmd.Parameters["@work_start_date"].Value = dWorkStart.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@ssn"].Value = InputTable.Rows[i]["SSN"].ToString().Replace("-", "").Trim();
                                cmd.Parameters["@work_department"].Value = String.Empty;
                                cmd.Parameters["@work_division"].Value = String.Empty;
                                cmd.Parameters["@project_gl"].Value = String.Empty;
                                cmd.Parameters["@job_gl"].Value = String.Empty;
                                cmd.Parameters["@union_code"].Value = InputTable.Rows[i]["union_id"].ToString().Trim();
                                cmd.Parameters["@earnings_code"].Value = strPayType;
                                cmd.Parameters["@performance_type"].Value = InputTable.Rows[i]["performance_type"].ToString().Trim();
                                cmd.Parameters["@contract_name"].Value = InputTable.Rows[i]["contract_name"].ToString().Trim();
                                cmd.Parameters["@worker_comp_type"].Value = InputTable.Rows[i]["worker_comp_type"].ToString().Trim();
                                cmd.Parameters["@paid_rate"].Value = nRate;
                                cmd.Parameters["@scale_rate"].Value = nScaleRate;
                                cmd.Parameters["@cost_code"].Value = InputTable.Rows[i]["cost_code"].ToString().Trim();
                                cmd.Parameters["@pay_period"].Value = InputTable.Rows[i]["pay_period"].ToString().Trim();
                                cmd.Parameters["@work_units"].Value = nHours;
                                switch (strScaleRate)
                                {
                                    case "1.0":
                                        cmd.Parameters["@num_100_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    case "1.5":
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    case "2.0":
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    default:
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@oth_multiplier"].Value = "1";
                                        break;
                                }
                                cmd.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@update_user"].Value = nCapsPayUserId;
                                cmd.Parameters["@id_contract"].Value = InputTable.Rows[i]["idContract"].ToString().Trim();
                                cmd.Prepare();
                                //System.Console.WriteLine(cmd.CommandText);
                                cmd.ExecuteNonQuery();
                                if (bCameraExtraBump)
                                {
                                    cmd.Parameters["@earnings_code"].Value = "191";
                                    cmd.Parameters["@paid_rate"].Value = 50;
                                    cmd.Parameters["@scale_rate"].Value = 1.0;
                                    cmd.Parameters["@work_units"].Value = 1.0;
                                    cmd.Parameters["@num_100_hrs"].Value = 1.0;
                                    cmd.Parameters["@num_150_hrs"].Value = 0;
                                    cmd.Parameters["@num_200_hrs"].Value = 0;
                                    cmd.Parameters["@num_oth_hrs"].Value = 0;
                                    cmd.Parameters["@oth_multiplier"].Value = "0";
                                    cmd.Prepare();
                                    cmd.ExecuteNonQuery();
                                }
                            }
                        }
                    }
                    cmd.Dispose();
                }
            }
            WriteConnection.Close();
            WriteConnection.Dispose();
            //                this.Text = oCaption;
            //            }
        }

*/

/* 2015-06-10 new barry fialk
        public void CreateTimecardUploadFialk(object sender, EventArgs e)
        {
            //            if (rbtnEmployees.Checked.Equals(true))
            //            {
            //                this.PostEmployeesToCapsPay();
            //            }
            //            else
            //            {
            String strBatchId = CreateCapsPayBatchHeaderRecord("Timecard Upload Music Tour");
            DateTime dWorkStart;
            Boolean bCameraExtraBump = false;
            int nCapsPayUserId = GetCapsPayUserId();
            Interface.Properties.Settings appSettings = new Interface.Properties.Settings();
            MySql.Data.MySqlClient.MySqlConnection WriteConnection = new MySql.Data.MySqlClient.MySqlConnection();
            if (this.WriteServer.Trim().Length == 0)
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
            }
            else
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
            }

            WriteConnection.Open();

            if (WriteConnection.State == ConnectionState.Open)
            {
                // System.Console.WriteLine("connection open\n");
                if (InputTable.Rows.Count > 0)
                {
                    MySql.Data.MySqlClient.MySqlCommand cmd = new MySql.Data.MySqlClient.MySqlCommand();
                    cmd.Connection = WriteConnection;
                    cmd.CommandText = "INSERT INTO vi_interface_timecard (idinterface_batch, " +
                    "work_address_1, " +
                    "work_city, work_state, work_zip, work_country, work_start_date, " +
                    "ssn, work_department, work_division, project_gl, job_gl, " +
                    "union_code, earnings_code, performance_type, contract_name, " +
                    "worker_comp_type, paid_rate, scale_rate, cost_code, pay_period, " +
                    "work_units, num_100_hrs, num_150_hrs, num_200_hrs, num_oth_hrs, " +
                    "oth_multiplier, create_datetime, update_datetime, update_user, id_contract) " +
                    "VALUES (@idinterface_batch, " +
                    "@work_address_1, " +
                    "@work_city, @work_state, @work_zip, @work_country, @work_start_date, " +
                    "@ssn, @work_department, @work_division, @project_gl, @job_gl, " +
                    "@union_code, @earnings_code, @performance_type, @contract_name, " +
                    "@worker_comp_type, @paid_rate, @scale_rate, @cost_code, @pay_period, " +
                    "@work_units, @num_100_hrs, @num_150_hrs, @num_200_hrs, @num_oth_hrs, " +
                    "@oth_multiplier, @create_datetime, @update_datetime, @update_user, @id_contract) ";

                    cmd.Parameters.Add("@idinterface_batch", MySql.Data.MySqlClient.MySqlDbType.Int64);
                    cmd.Parameters.Add("@work_address_1", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@work_city", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@work_state", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@work_zip", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@work_country", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@work_start_date", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@ssn", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@work_department", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@work_division", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@project_gl", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@job_gl", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@union_code", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@earnings_code", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@performance_type", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@contract_name", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@worker_comp_type", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@paid_rate", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@scale_rate", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@cost_code", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@pay_period", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@work_units", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@num_100_hrs", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@num_150_hrs", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@num_200_hrs", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@num_oth_hrs", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@oth_multiplier", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@create_datetime", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@update_datetime", MySql.Data.MySqlClient.MySqlDbType.VarChar);
                    cmd.Parameters.Add("@update_user", MySql.Data.MySqlClient.MySqlDbType.Int32);
                    cmd.Parameters.Add("@id_contract", MySql.Data.MySqlClient.MySqlDbType.Int64);
                    cmd.Prepare();
                    // char[] delimiterChars = { ' ', ',', '.', ':', '\t' };
                    char[] delimiterChars = { '+', '\t' };
                    int nHoursIndex = 0;
                    Decimal nAmount = 0M;
                    Decimal nRate = 0M;
                    Decimal nScaleRate = 0M;
                    String strScaleRate = String.Empty;
                    String strPayType = String.Empty;
                    Decimal nHours = 0M;
                    for (int i = 0; i < InputTable.Rows.Count; i++)
                    {


                        // ///////////////////////////////////////////////////////////////////////////////////
                        // 2013-11-18: turnaound pay type hack
                        // ///////////////////////////////////////////////////////////////////////////////////

                        if (InputTable.Rows[i]["trnaround"].ToString().Trim().Length > 0)
                        {
                            try
                            {
                                strPayType = "198";
                                nScaleRate = 2.0M;
                                strScaleRate = "2.0";
                                nAmount = Convert.ToDecimal(InputTable.Rows[i]["trnaround"].ToString());
                                nRate = nAmount / (nScaleRate);
                            }
                            catch (Exception ex9)
                            {
                                nHours = 0M;
                                nScaleRate = 1.0M;
                                nAmount = 0M;
                                nRate = 0M;
                            }

                            if (nAmount != 0M)
                            {
                                //this.Text = "Importing: " + (i + 1).ToString() + " of " + InputTable.Rows.Count.ToString() + " timecards";
                                //this.Refresh();
                                //Application.DoEvents();
                                cmd.Parameters["@idinterface_batch"].Value = this.BatchId;
                                if (InputTable.Rows[i]["WorkState"].ToString().Equals("HS"))
                                {
                                    cmd.Parameters["@work_address_1"].Value = InputTable.Rows[i]["home_address_1"].ToString();
                                    //cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                    cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                    //cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["home_zip"].ToString().PadRight(5).Substring(0, 5);
                                    //cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["home_country"].ToString();


                                    cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["project_state"].ToString();
                                    //cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                    cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["project_zip"].ToString().PadRight(5).Substring(0, 5);
                                    cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["project_country"].ToString();


                                }
                                else
                                {
                                    cmd.Parameters["@work_address_1"].Value = " ";
                                    cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["WorkState"].ToString();
                                    cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["WorkCity"].ToString();
                                    cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["WorkZip"].ToString().PadRight(5).Substring(0, 5);
                                    cmd.Parameters["@work_country"].Value = "US";
                                }
                                dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["work_start_date"].ToString());
                                cmd.Parameters["@work_start_date"].Value = dWorkStart.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@ssn"].Value = InputTable.Rows[i]["SSN"].ToString().Replace("-", "").Trim();
                                cmd.Parameters["@work_department"].Value = String.Empty;
                                cmd.Parameters["@work_division"].Value = String.Empty;
                                cmd.Parameters["@project_gl"].Value = String.Empty;
                                cmd.Parameters["@job_gl"].Value = String.Empty;
                                cmd.Parameters["@union_code"].Value = InputTable.Rows[i]["union_id"].ToString().Trim();
                                cmd.Parameters["@earnings_code"].Value = strPayType;
                                cmd.Parameters["@performance_type"].Value = InputTable.Rows[i]["performance_type"].ToString().Trim();
                                cmd.Parameters["@contract_name"].Value = InputTable.Rows[i]["contract_name"].ToString().Trim();
                                cmd.Parameters["@worker_comp_type"].Value = InputTable.Rows[i]["worker_comp_type"].ToString().Trim();
          
// update int_barry2 set camextra = 50,[str] = [str]-50 where [str] > 368.88 and cperftype = 'CAMR' and cconttype IN ('BAR', 'BAR2') and userid = @suserid;
// update int_barry2 set camextra = 50,[str] = [str]-50 where [str] > 309.28 and cperftype = 'CAMR' and cconttype IN ('BAR3') and userid = @suserid;
          
                                cmd.Parameters["@paid_rate"].Value = nRate;
                                cmd.Parameters["@scale_rate"].Value = nScaleRate;
                                cmd.Parameters["@cost_code"].Value = InputTable.Rows[i]["cost_code"].ToString().Trim();
                                cmd.Parameters["@pay_period"].Value = InputTable.Rows[i]["pay_period"].ToString().Trim();
                                cmd.Parameters["@work_units"].Value = 1.0;
                                switch (strScaleRate)
                                {
                                    case "1.0":
                                        cmd.Parameters["@num_100_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    case "1.5":
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    case "2.0":
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "1";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    default:
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@oth_multiplier"].Value = "1";
                                        break;
                                }
                                cmd.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@update_user"].Value = nCapsPayUserId;
                                cmd.Parameters["@id_contract"].Value = InputTable.Rows[i]["idContract"].ToString().Trim();
                                cmd.Prepare();
                                //System.Console.WriteLine(cmd.CommandText);
                                cmd.ExecuteNonQuery();
                            }
                        }
                        // ///////////////////////////////////////////////////////////////////////////////////////






                        String strAllHours = InputTable.Rows[i]["hrs worked"].ToString();
                        String[] strTokens = strAllHours.Split(delimiterChars);
                        nHoursIndex = 0;
                        foreach (String strHours in strTokens)
                        {
                            nHoursIndex++;
                            // 1 to 3 apply:  4 should never happen as users are not keying this in
                            // 1 = 8 hr rate
                            // 2 = ot rate
                            // 3 = mp rate
                            // 4 = trnaround
                            
                            try
                            {
                                bCameraExtraBump = false;
                                nHours = Convert.ToDecimal(strHours);
                                switch (nHoursIndex)
                                {
                                    case 1:
                                        strPayType = "10";
                                        nScaleRate = 1.0M;
                                        strScaleRate = "1.0";
                                        bCameraExtraBump = false;
                                        nAmount = Convert.ToDecimal(InputTable.Rows[i]["8 hr rate"].ToString());
                                        if (
                                            (nAmount > 376.64M) &&
                                            (InputTable.Rows[i]["performance_type"].ToString().Trim().Equals("CAMR")) &&
                                            (
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR")) ||
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR"))
                                             )
                                            )
                                        {
                                            bCameraExtraBump = true;
                                            nAmount = nAmount - 50M;
                                        }
                                        if (
                                            (nAmount > 345.44M) &&
                                            (InputTable.Rows[i]["performance_type"].ToString().Trim().Equals("CAMR")) &&
                                            (
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR2")) ||
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR2"))
                                             )
                                            )
                                        {
                                            bCameraExtraBump = true;
                                            nAmount = nAmount - 50M;
                                        }
                                      


                                        if (
                                            (nAmount > 314.96M) &&
                                            (InputTable.Rows[i]["performance_type"].ToString().Trim().Equals("CAMR")) &&
                                            (
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR3")) ||
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR3"))
                                             )
                                            )
                                        {
                                            bCameraExtraBump = true;
                                            nAmount = nAmount - 50M;
                                        }


                                        if (
                                            (nAmount > 452.88M) &&
                                            (InputTable.Rows[i]["performance_type"].ToString().Trim().Equals("CAMR")) &&
                                            (
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR4")) ||
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR4"))
                                             )
                                            )
                                        {
                                            bCameraExtraBump = true;
                                            nAmount = nAmount - 50M;
                                        }


                                        if (
                                            (nAmount > 496.88M) &&
                                            (InputTable.Rows[i]["performance_type"].ToString().Trim().Equals("CAMR")) &&
                                            (
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR5")) ||
                                                (InputTable.Rows[i]["am_contract_type"].ToString().Trim().Equals("BAR5"))
                                             )
                                            )
                                        {
                                            bCameraExtraBump = true;
                                            nAmount = nAmount - 50M;
                                        }

  
   //                                     update int_barry2 set camextra = 50,[str] = [str]-50 where [str] > 368.88 and cperftype = 'CAMR' and cconttype IN ('BAR', 'BAR2') and userid = @suserid;
   //                                     update int_barry2 set camextra = 50,[str] = [str]-50 where [str] > 309.28 and cperftype = 'CAMR' and cconttype IN ('BAR3') and userid = @suserid;
//                                        set @paytype = '191';
  

                                        nRate = nAmount / (nHours * nScaleRate);
                                        break;
                                    case 2:
                                        strPayType = "15";
                                        nScaleRate = 1.5M;
                                        strScaleRate = "1.5";
                                        nAmount = Convert.ToDecimal(InputTable.Rows[i]["ot rate"].ToString());
                                        nRate = nAmount / (nHours * nScaleRate);
                                        break;
                                    case 3:
                                        strPayType = "323";
                                        nScaleRate = 1.0M;
                                        strScaleRate = "1.0";
                                        nAmount = Convert.ToDecimal(InputTable.Rows[i]["mp rate"].ToString());
                                        nRate = nAmount / (nHours * nScaleRate);
                                        break;
                                    default:
                                        nScaleRate = 1.0M;
                                        strScaleRate = "1.0";
                                        strPayType = "10";
                                        nAmount = Convert.ToDecimal(InputTable.Rows[i]["trnaround"].ToString());
                                        break;
                                }
                            }
                            catch (Exception ex9)
                            {
                                nHours = 0M;
                                nScaleRate = 1.0M;
                                nAmount = 0M;
                                nRate = 0M;
                            }


                            if (nAmount != 0M)
                            {
                                //this.Text = "Importing: " + (i + 1).ToString() + " of " + InputTable.Rows.Count.ToString() + " timecards";
                                //this.Refresh();
                                //Application.DoEvents();
                                cmd.Parameters["@idinterface_batch"].Value = this.BatchId;
                                if (InputTable.Rows[i]["WorkState"].ToString().Equals("HS"))
                                {
                                    cmd.Parameters["@work_address_1"].Value = InputTable.Rows[i]["home_address_1"].ToString();
                                    //cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["home_state"].ToString();
                                    cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                    //cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["home_zip"].ToString().PadRight(5).Substring(0, 5);
                                    //cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["home_country"].ToString();


                                    cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["project_state"].ToString();
                                    //cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["home_city"].ToString();
                                    cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["project_zip"].ToString().PadRight(5).Substring(0, 5);
                                    cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["project_country"].ToString();


                                }
                                else
                                {
                                    cmd.Parameters["@work_address_1"].Value = " ";
                                    cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["WorkState"].ToString();
                                    cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["WorkCity"].ToString();
                                    cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["WorkZip"].ToString().PadRight(5).Substring(0, 5);
                                    cmd.Parameters["@work_country"].Value = "US";
                                }
                                dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["work_start_date"].ToString());
                                cmd.Parameters["@work_start_date"].Value = dWorkStart.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@ssn"].Value = InputTable.Rows[i]["SSN"].ToString().Replace("-", "").Trim();
                                cmd.Parameters["@work_department"].Value = String.Empty;
                                cmd.Parameters["@work_division"].Value = String.Empty;
                                cmd.Parameters["@project_gl"].Value = String.Empty;
                                cmd.Parameters["@job_gl"].Value = String.Empty;
                                cmd.Parameters["@union_code"].Value = InputTable.Rows[i]["union_id"].ToString().Trim();
                                cmd.Parameters["@earnings_code"].Value = strPayType;
                                cmd.Parameters["@performance_type"].Value = InputTable.Rows[i]["performance_type"].ToString().Trim();
                                cmd.Parameters["@contract_name"].Value = InputTable.Rows[i]["contract_name"].ToString().Trim();
                                cmd.Parameters["@worker_comp_type"].Value = InputTable.Rows[i]["worker_comp_type"].ToString().Trim();
                                cmd.Parameters["@paid_rate"].Value = nRate;
                                cmd.Parameters["@scale_rate"].Value = nScaleRate;
                                cmd.Parameters["@cost_code"].Value = InputTable.Rows[i]["cost_code"].ToString().Trim();
                                cmd.Parameters["@pay_period"].Value = InputTable.Rows[i]["pay_period"].ToString().Trim();
                                cmd.Parameters["@work_units"].Value = nHours;
                                switch (strScaleRate)
                                {
                                    case "1.0":
                                        cmd.Parameters["@num_100_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    case "1.5":
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    case "2.0":
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@num_oth_hrs"].Value = "0";
                                        cmd.Parameters["@oth_multiplier"].Value = "0";
                                        break;
                                    default:
                                        cmd.Parameters["@num_100_hrs"].Value = "0";
                                        cmd.Parameters["@num_150_hrs"].Value = "0";
                                        cmd.Parameters["@num_200_hrs"].Value = "0";
                                        cmd.Parameters["@num_oth_hrs"].Value = nHours.ToString();
                                        cmd.Parameters["@oth_multiplier"].Value = "1";
                                        break;
                                }
                                cmd.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                cmd.Parameters["@update_user"].Value = nCapsPayUserId;
                                cmd.Parameters["@id_contract"].Value = InputTable.Rows[i]["idContract"].ToString().Trim();
                                cmd.Prepare();
                                //System.Console.WriteLine(cmd.CommandText);
                                cmd.ExecuteNonQuery();
                                if (bCameraExtraBump)
                                {
                                    cmd.Parameters["@earnings_code"].Value = "191";
                                    cmd.Parameters["@paid_rate"].Value = 50;
                                    cmd.Parameters["@scale_rate"].Value = 1.0;
                                    cmd.Parameters["@work_units"].Value = 1.0;
                                    cmd.Parameters["@num_100_hrs"].Value = 1.0;
                                    cmd.Parameters["@num_150_hrs"].Value = 0;
                                    cmd.Parameters["@num_200_hrs"].Value = 0;
                                    cmd.Parameters["@num_oth_hrs"].Value = 0;
                                    cmd.Parameters["@oth_multiplier"].Value = "0";
                                    cmd.Prepare();
                                    cmd.ExecuteNonQuery();
                                }
                            }
                        }
                    }
                    cmd.Dispose();
                }
            }
            WriteConnection.Close();
            WriteConnection.Dispose();
            //                this.Text = oCaption;
            //            }
        }
        */
        public void CreateTimecardUploadVenue(object sender, EventArgs e)
        {

            // String[] strPaymentFields = {"Amount", "Per Diem - Non Taxable", "Per Diem-Taxable", "Advance", "Per-Diem Advance", "Misc Deductions", "Reimbursement", "401K"};
            // String[] strPaymentFields = { "Amount", "PerDiemNon", "PerDiemTax", "Advance", "PerDiemAdvance", "MiscDeductions", "Reim"};
            String[] strPaymentFields     = {"straight_time_hours",           "overtime_hours",   "double_time_hours", "show_straight_time_hours", "show_overtime_hours", "per_diem_taxable", "per_diem_nontaxable", "miscellaneous_pay_taxable", "miscellaneous_pay_nontaxable", "culinary_amount", "blue_cross_insurance_amount", "miscellaneous_deduction",      "broadcast_hours",          "break_hours_1",     "break_hours_2",      "broadcast_holiday_7th",      "admin_hours", "vacation_pay_amount", "premium_pay"};
            String[] strRateFields = { "hourly_rate",                       "overtime_rate",    "double_time_rate", "show_straight_time_rate", "show_overtime_rate", "per_diem_rate",       "per_diem_rate",        "miscellaneous_pay_rate",    "miscellaneous_pay_rate",       "culinary_rate",    "blue_cross_insurance_rate",   "miscellaneous_deduction_rate", "broadcast_rate",           "break_hours_1_rate", "break_hours_2_rate", "broadcast_holiday_7th_rate", "admin_rate", "vacation_pay_rate", "premium_pay"};
            String[] strPaymentTypeFields = { "10",                         "15",               "20",               "228",                       "238",                   "193",              "194",                  "MISC",                     "MISC",                         "312",              "312",                          "312",                              "10",                   "312",                  "312",                  "312",                       "318",      "61", "012P"};
            if ((this.InputFormat.Equals("LV-RIPC01-SM")) || (this.InputFormat.Equals("LV-RIPC02-ES")) || (this.InputFormat.Equals("LV-RIPC01-ES")))
            {
                 //strPaymentTypeFields = { "10", "15", "20", "228", "238", "193", "194", "MISC", "MISC", "312", "312", "312", "10", "312", "312", "312", "318", "61" };
                 strPaymentTypeFields[0] = "001";
                 strPaymentTypeFields[1] = "010";
                 strPaymentTypeFields[2] = "011";
                 strPaymentTypeFields[7] = "012";

            }
            /*
            The column SHOWST should be pay type: 228
            The column SHOWOT should be pay type: 238
            The column Admin should be pay type: 318
              */
            String strBatchId = CreateCapsPayBatchHeaderRecord("Venue Timecard Upload");
            DateTime dWorkStart;
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
            if (this.WriteServer.Trim().Length == 0)
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
            }
            else
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
            }

            WriteConnection.Open();

            if (WriteConnection.State == ConnectionState.Open)
            {
                // System.Console.WriteLine("connection open\n");
                if (InputTable.Rows.Count > 0)
                {
                   System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                    cmd.Connection = WriteConnection;



                    // 2014-01-21: additions
                    // %work_end_date% %week_start_date%
                    // @work_end_date, @week_start_date


                    String strInsertCommand = String.Empty;

                    if (this.SchemaFormat.Equals("idColumnName"))
                    {
                        strInsertCommand = "INSERT INTO vi_interface_timecard (idInterface_batch, " +
                        "idclient_prod_job_num, work_address_1, " +
                        "work_city, work_state, work_zip, work_country, work_start_date, " +
                        "ssn, work_department, work_division, project_gl, job_gl, " +
                        "union_code, earnings_code, performance_type, contract_name, " +
                        "worker_comp_type, paid_rate, scale_rate, cost_code, pay_period, " +
                        "work_units, num_100_hrs, num_150_hrs, num_200_hrs, num_oth_hrs, " +
                        "oth_multiplier, misc_amount, create_datetime, update_datetime, update_user, id_contract, %work_end_date% %week_start_date% per_diem_amount) " +
                        "VALUES (@idInterface_batch, " +
                        "@idclient_prod_job_num,  @work_address_1, " +
                        "@work_city, @work_state, @work_zip, @work_country, @work_start_date, " +
                        "@ssn, @work_department, @work_division, @project_gl, @job_gl, " +
                        "@union_code, @earnings_code, @performance_type, @contract_name, " +
                        "@worker_comp_type, @paid_rate, @scale_rate, @cost_code, @pay_period, " +
                        "@work_units, @num_100_hrs, @num_150_hrs, @num_200_hrs, @num_oth_hrs, " +
                        "@oth_multiplier, @misc_amount, @create_datetime, @update_datetime, @update_user, @id_contract, @work_end_date@ @week_start_date@ @per_diem_amount) ";

                    }
                    else
                    {
                        strInsertCommand = "INSERT INTO CapsPay.vi_interface_timecard (Interface_Batch_Id, " +
                        "client_prod_job_num, work_address_1, " +
                        "work_city, work_state, work_zip, work_country, work_start_date, " +
                        "ssn, work_department, work_division, project_gl, job_gl, " +
                        "union_code, earnings_code, performance_type, contract_name, " +
                        "worker_comp_type, paid_rate, scale_rate, cost_code, pay_period, " +
                        "work_units, num_100_hrs, num_150_hrs, num_200_hrs, num_oth_hrs, " +
                        "oth_multiplier, misc_amount, created_on, updated_on, updated_by, contract_id, Alternate_Employee_ID, %work_end_date% %week_start_date% per_diem_amount) " +
                        "VALUES (@idInterface_batch, " +
                        "@idclient_prod_job_num,  @work_address_1, " +
                        "@work_city, @work_state, @work_zip, @work_country, @work_start_date, " +
                        "@ssn, @work_department, @work_division, @project_gl, @job_gl, " +
                        "@union_code, @earnings_code, @performance_type, @contract_name, " +
                        "@worker_comp_type, @paid_rate, @scale_rate, @cost_code, @pay_period, " +
                        "@work_units, @num_100_hrs, @num_150_hrs, @num_200_hrs, @num_oth_hrs, " +
                        "@oth_multiplier, @misc_amount, @create_datetime, @update_datetime, @update_user, @id_contract, @Alternate_Employee_ID, @work_end_date@ @week_start_date@ @per_diem_amount) ";
                    }

                    cmd.Parameters.Add("@idInterface_batch", System.Data.SqlDbType.BigInt);
                    cmd.Parameters.Add("@idclient_prod_job_num", System.Data.SqlDbType.BigInt);
                    cmd.Parameters.Add("@work_address_1", System.Data.SqlDbType.VarChar, 40);
                    cmd.Parameters.Add("@work_city", System.Data.SqlDbType.VarChar, 30);
                    cmd.Parameters.Add("@work_state", System.Data.SqlDbType.VarChar, 2);
                    cmd.Parameters.Add("@work_zip", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@work_country", System.Data.SqlDbType.VarChar, 3);
                    cmd.Parameters.Add("@work_start_date", System.Data.SqlDbType.DateTime);
                    // cmd.Parameters.Add("@work_start_date", System.Data.SqlDbType.DateTime);
                    cmd.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar, 11);
                    cmd.Parameters.Add("@Alternate_Employee_ID", System.Data.SqlDbType.VarChar, 20);
                    cmd.Parameters.Add("@work_department", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@work_division", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@project_gl", System.Data.SqlDbType.VarChar, 12);
                    cmd.Parameters.Add("@job_gl", System.Data.SqlDbType.VarChar, 12);
                    cmd.Parameters.Add("@union_code", System.Data.SqlDbType.VarChar, 10);
                    cmd.Parameters.Add("@earnings_code", System.Data.SqlDbType.VarChar, 40);
                    cmd.Parameters.Add("@performance_type", System.Data.SqlDbType.VarChar, 20);
                    cmd.Parameters.Add("@contract_name", System.Data.SqlDbType.VarChar, 128);
                    cmd.Parameters.Add("@worker_comp_type", System.Data.SqlDbType.VarChar, 10);

                    cmd.Parameters.Add("@paid_rate", System.Data.SqlDbType.Decimal, 16);
                    cmd.Parameters["@paid_rate"].Precision = 16;
                    cmd.Parameters["@paid_rate"].Scale = 4;

                    cmd.Parameters.Add("@scale_rate", System.Data.SqlDbType.Decimal, 16);
                    cmd.Parameters["@scale_rate"].Precision = 16;
                    cmd.Parameters["@scale_rate"].Scale = 4;

                    cmd.Parameters.Add("@cost_code", System.Data.SqlDbType.VarChar, 20);
                    cmd.Parameters.Add("@pay_period", System.Data.SqlDbType.VarChar, 2);

                    cmd.Parameters.Add("@work_units", System.Data.SqlDbType.Decimal, 16);
                    cmd.Parameters["@work_units"].Precision = 16;
                    cmd.Parameters["@work_units"].Scale = 4;

                    cmd.Parameters.Add("@num_100_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_100_hrs"].Precision = 5;
                    cmd.Parameters["@num_100_hrs"].Scale = 2;

                    cmd.Parameters.Add("@num_150_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_150_hrs"].Precision = 5;
                    cmd.Parameters["@num_150_hrs"].Scale = 2;

                    cmd.Parameters.Add("@num_200_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_200_hrs"].Precision = 5;
                    cmd.Parameters["@num_200_hrs"].Scale = 2;

                    cmd.Parameters.Add("@num_oth_hrs", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@num_oth_hrs"].Precision = 5;
                    cmd.Parameters["@num_oth_hrs"].Scale = 2;

                    cmd.Parameters.Add("@oth_multiplier", System.Data.SqlDbType.Decimal, 5);
                    cmd.Parameters["@oth_multiplier"].Precision = 5;
                    cmd.Parameters["@oth_multiplier"].Scale = 2;

                    cmd.Parameters.Add("@per_diem_amount", System.Data.SqlDbType.Decimal, 16);
                    cmd.Parameters["@per_diem_amount"].Precision = 16;
                    cmd.Parameters["@per_diem_amount"].Scale = 2;

                    cmd.Parameters.Add("@misc_amount", System.Data.SqlDbType.Decimal, 16);
                    cmd.Parameters["@misc_amount"].Precision = 16;
                    cmd.Parameters["@misc_amount"].Scale = 2;

                    cmd.Parameters.Add("@create_datetime", System.Data.SqlDbType.DateTime);
                    cmd.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime);
                    cmd.Parameters.Add("@update_user", System.Data.SqlDbType.Int);
                    cmd.Parameters.Add("@id_contract", System.Data.SqlDbType.BigInt);

                    // 2014-01-22: work_end_date, week_start_date additions
                    if (UseWorkEndDate.Equals(true))
                    {
                        cmd.Parameters.Add("@work_end_date", System.Data.SqlDbType.VarChar, 10);
                        strInsertCommand = strInsertCommand.Replace("%work_end_date%", "work_end_date, ").Replace("@work_end_date@", "@work_end_date, ");
                    }
                    else
                    {
                        cmd.Parameters.Add("@work_end_date", System.Data.SqlDbType.VarChar, 10);
                        strInsertCommand = strInsertCommand.Replace("%work_end_date%", "work_end_date, ").Replace("@work_end_date@", "@work_end_date, ");
                        // strInsertCommand = strInsertCommand.Replace("%work_end_date%", "").Replace("@work_end_date@", "");
                    }
                    if (UseWeekStartDate.Equals(true))
                    {
                        cmd.Parameters.Add("@week_start_date", System.Data.SqlDbType.DateTime);
                        strInsertCommand = strInsertCommand.Replace("%week_start_date%", "week_start_date, ").Replace("@week_start_date@", "@week_start_date, ");
                    }
                    else 
                    {
                        cmd.Parameters.Add("@week_start_date", System.Data.SqlDbType.DateTime);
                        strInsertCommand = strInsertCommand.Replace("%week_start_date%", "week_start_date, ").Replace("@week_start_date@", "@week_start_date, ");
                        // strInsertCommand = strInsertCommand.Replace("%week_start_date%", "").Replace("@week_start_date@", "");
                    }

                    cmd.CommandText = strInsertCommand.ToString();

                    cmd.Prepare();
                    for (int i = 0; i < InputTable.Rows.Count; i++)
                    {
                        if (m_ParentStatusLabel != null)
                        {
                            m_ParentStatusLabel.Text = i.ToString() + " of " + InputTable.Rows.Count.ToString();
                        }
                        for (int p = 0; p < strPaymentFields.Length; p++)
                        {
                            String strPaymentField = strPaymentFields[p];
                            String strRateField = strRateFields[p];
                            String strPaymentTypeField = strPaymentTypeFields[p];
                            Decimal nUnitRate = 0M, nPaidAmount = 0M;

                            // System.Console.WriteLine("{0}:{1}:{2}", i, strPaymentField, strRateField);
                            
                            if (strPaymentField.Contains("miscellanous_pay_taxable") || strPaymentField.Contains("miscellanous_pay_nontaxable"))
                            {
                                
                                if (InputTable.Columns.Contains("miscellaneous_pay_taxable"))
                                {
                                    System.Console.WriteLine("miscellanous_pay_taxable");
                                }
                                else if (InputTable.Columns.Contains("miscellaneous_pay_nontaxable"))
                                {
                                    System.Console.WriteLine("miscellaneous_pay_nontaxable");
                                }
                                else
                                {
                                    for (int k = 0; k < InputTable.Columns.Count; k++)
                                        System.Console.WriteLine("{0}:{1}\n", k, InputTable.Columns[k].ColumnName.ToString());
                                }

                            }

                            if (InputTable.Columns.Contains(strPaymentField))
                            {
                                cmd.Parameters["@misc_amount"].Value = "0";
                                if (InputTable.Rows[i][strPaymentField].ToString().Trim().Length == 0)
                                    nPaidAmount = 0;
                                else
                                {
                                    String strAmountPaid = Math.Round(Decimal.Parse(InputTable.Rows[i][strPaymentField].ToString().Trim(), System.Globalization.NumberStyles.Any), 2).ToString();
                                    if (strAmountPaid.Equals("-")) nPaidAmount = 0;
                                    else nPaidAmount = Math.Round(Decimal.Parse(strAmountPaid, System.Globalization.NumberStyles.Any), 2);
                                    // nPaidAmount = Double.Parse(strAmountPaid, , System.Globalization.NumberStyles.Any);
                                    // originally, else nPaidAmount = (Convert.ToDecimal(strAmountPaid));
                                    // recommended, else nPaidAmount =  Decimal.Parse("1.11111117E+9", System.Globalization.NumberStyles.Any);
                                }
                                if (InputTable.Columns.Contains(strRateField))
                                {
                                    if (InputTable.Rows[i][strRateField].ToString().Trim().Length == 0)
                                        nUnitRate = 0;
                                    else
                                    {
                                        String strUnitRate = InputTable.Rows[i][strRateField].ToString().Trim();
                                        if (strUnitRate.Equals("-")) nUnitRate = 0;
                                        else nUnitRate = Math.Round(Decimal.Parse(strUnitRate, System.Globalization.NumberStyles.Any), 4);
                                    }
                                }
                                else if (InputTable.Columns.Contains("hourly_rate"))
                                {
                                    String strHourlyRate = InputTable.Rows[i]["hourly_rate"].ToString().Trim();
                                    if (strHourlyRate.Length == 0) strHourlyRate = "0.00";
                                    nUnitRate = Math.Round(Decimal.Parse(strHourlyRate, System.Globalization.NumberStyles.Any), 4);
                                }
                                else
                                {
                                    nUnitRate = 1M;
                                    switch (strPaymentField)
                                    {
                                        case "Misc Pay":
                                        case "misc pay":
                                        case "Misc_Pay":
                                        case "misc_pay":
                                        case "misc_amount":
                                        case "Misc_Amount":
                                        case "miscellaneous_pay_taxable":
                                        case "miscellaneous_pay_nontaxable":
                                        case "miscellaneous pay":
                                        case "Miscellaneous Pay":
                                            if (InputTable.Columns.Contains(strPaymentField))
                                            {
                                                try
                                                {
                                                    nUnitRate = Convert.ToDecimal(InputTable.Rows[i][strPaymentField].ToString().Trim());
                                                    nPaidAmount = Convert.ToDecimal(InputTable.Rows[i][strPaymentField].ToString().Trim());
                                                }
                                                catch (Exception ex99)
                                                {
                                                    nUnitRate = 1M;
                                                }
                                            }
                                            break;
                                    }

                                }
                                if (nPaidAmount != 0)
                                {
                                    cmd.Parameters["@idInterface_batch"].Value = this.BatchId;
                                    if (InputTable.Columns.Contains("client_production_job_description"))
                                    {
                                            cmd.Parameters["@idclient_prod_job_num"].Value = InputTable.Rows[i]["idclient_prod_job_num"].ToString(); 
                                    }
                                    else if (InputTable.Columns.Contains("idclient_prod_job_num"))
                                    {
                                        if (InputTable.Rows[i]["idclient_prod_job_num"] == DBNull.Value)
                                            cmd.Parameters["@idclient_prod_job_num"].Value = DBNull.Value;
                                        else if (InputTable.Rows[i]["idclient_prod_job_num"].ToString().Equals("0"))
                                            cmd.Parameters["@idclient_prod_job_num"].Value = DBNull.Value;
                                        else
                                        {
                                            cmd.Parameters["@idclient_prod_job_num"].Value = InputTable.Rows[i]["idclient_prod_job_num"].ToString();
                                        }
                                    }
                                    else
                                        cmd.Parameters["@idclient_prod_job_num"].Value = DBNull.Value;

                                    String strWorkState = String.Empty;
                                    if (InputTable.Columns.Contains("WorkState"))
                                        strWorkState = InputTable.Rows[i]["WorkState"].ToString();
                                    else if (InputTable.Columns.Contains("project_state"))
                                        strWorkState = InputTable.Rows[i]["project_state"].ToString();

                                    // System.Console.WriteLine(strWorkState);
                                    cmd.Parameters["@work_address_1"].Value = " ";
                                    cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["project_state"].ToString();
                                    // cmd.Parameters["@work_state"].Value = InputTable.Rows[i]["loc_code"].ToString();
                                    if (InputTable.Columns.Contains("project_city"))
                                    {
                                        cmd.Parameters["@work_city"].Value = InputTable.Rows[i]["project_city"].ToString();
                                    }
                                    if (InputTable.Columns.Contains("project_zip"))
                                    {
                                        cmd.Parameters["@work_zip"].Value = InputTable.Rows[i]["project_zip"].ToString().PadRight(10).Substring(0, 10);
                                    }
                                    if (InputTable.Columns.Contains("project_country"))
                                    {
                                        cmd.Parameters["@work_country"].Value = InputTable.Rows[i]["project_country"].ToString().PadRight(5).Substring(0, 5);
                                    }
                                    if (InputTable.Columns.Contains("earnings_code") && (!InputFormat.Equals("LV-RIPC02-SM")))
                                    {
                                        cmd.Parameters["@earnings_code"].Value = strPaymentTypeField;
                                        /* 2013-12-18: consider changing the staging table to add payment_type columns for each payment type
                                        if (String.IsNullOrEmpty(InputTable.Rows[i]["earnings_code"].ToString()) == true)
                                            cmd.Parameters["@earnings_code"].Value = strPaymentTypeField;
                                        else
                                            cmd.Parameters["@earnings_code"].Value = InputTable.Rows[i]["earnings_code"].ToString().Trim();
                                         */
                                    }
                                    else
                                    {
                                        if (!InputFormat.Equals("LV-RIPC02-SM"))
                                        {
                                            cmd.Parameters["@earnings_code"].Value = strPaymentTypeField;
                                        }
                                    }
                                    cmd.Parameters["@work_start_date"].Value = InputTable.Rows[i]["work_start_date"].ToString();
                                    cmd.Parameters["@ssn"].Value = InputTable.Rows[i]["SSN"].ToString().Replace("-", "").Trim();
                                    cmd.Parameters["@Alternate_Employee_ID"].Value = InputTable.Rows[i]["EmployeeID"].ToString().Trim();

                                    if (InputTable.Columns.Contains("work_department"))
                                    {
                                        cmd.Parameters["@work_department"].Value = InputTable.Rows[i]["work_department"].ToString().Trim();
                                    }
                                    else
                                    {
                                        cmd.Parameters["@work_department"].Value = String.Empty;
                                    }

                                    if (InputTable.Columns.Contains("work_division"))
                                    {
                                        cmd.Parameters["@work_division"].Value = InputTable.Rows[i]["work_division"].ToString().Trim();
                                    }
                                    else
                                    {
                                        cmd.Parameters["@work_division"].Value = String.Empty;
                                    }

                                    if (InputTable.Columns.Contains("project_gl"))
                                    {
                                        cmd.Parameters["@project_gl"].Value = InputTable.Rows[i]["project_gl"].ToString().Trim();
                                    }
                                    else
                                    {
                                        cmd.Parameters["@project_gl"].Value = String.Empty;
                                    }

                                    if (InputTable.Columns.Contains("job_gl"))
                                    {
                                        cmd.Parameters["@job_gl"].Value = InputTable.Rows[i]["job_gl"].ToString().Trim();
                                    }
                                    else
                                    {
                                        cmd.Parameters["@job_gl"].Value = String.Empty;
                                    }

                                    String strUnionField = String.Empty;
                                    if (InputTable.Columns.Contains("union"))
                                        strUnionField = "union";
                                    else if (InputTable.Columns.Contains("union_code"))
                                        strUnionField = "union_code";
                                    else if (InputTable.Columns.Contains("union_id"))
                                        strUnionField = "union_id";
                                    else
                                        strUnionField = "cunionno";
                                    if (InputTable.Rows[i][strUnionField].ToString().Trim().Length == 0) cmd.Parameters["@union_code"].Value = "NON";
                                    else cmd.Parameters["@union_code"].Value = InputTable.Rows[i][strUnionField].ToString().Trim();

                                    cmd.Parameters["@performance_type"].Value = InputTable.Rows[i]["performance_type"].ToString().Trim();
                                    cmd.Parameters["@contract_name"].Value = InputTable.Rows[i]["contract_name"].ToString().Trim();
                                    cmd.Parameters["@worker_comp_type"].Value = InputTable.Rows[i]["worker_comp_type"].ToString().Trim();

                                    /* 2014-02-06: remove use below premium pay algorithm
                                     if (strPaymentField.Equals("premium_pay"))
                                        cmd.Parameters["@work_units"].Value = "1.0";
                                    else
                                        cmd.Parameters["@work_units"].Value = InputTable.Rows[i][strPaymentField].ToString().Trim();
                                    */
                                    if (InputTable.Columns.Contains("work_units"))
                                    {
                                        cmd.Parameters["@work_units"].Value = Math.Round(Decimal.Parse(InputTable.Rows[i]["work_units"].ToString().Trim(), System.Globalization.NumberStyles.Any), 4);

                                    }
                                    else cmd.Parameters["@work_units"].Value = 0.00;
                                    /* 2013-12-18
                                    if (InputTable.Columns.Contains(strPaymentField))
                                        cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i][strPaymentField].ToString().Trim();
                                    else if (InputTable.Columns.Contains("hourly_rate"))
                                        cmd.Parameters["@paid_rate"].Value = InputTable.Rows[i]["hourly_rate"].ToString().Trim();
                                    */
                                    // 2013-12-18
                                    cmd.Parameters["@per_diem_amount"].Value = "0";
                                    switch (strPaymentField)
                                    {
                                        case "straight_time_hours":
                                        case "show_straight_time_hours": // Math.Round(Decimal.Parse(strAmountPaid, System.Globalization.NumberStyles.Any), 2);
                                            cmd.Parameters["@work_units"].Value = Math.Round(Decimal.Parse(InputTable.Rows[i]["straight_time_hours"].ToString().Trim(), System.Globalization.NumberStyles.Any), 4);
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@paid_rate"].Value = nUnitRate;
                                            break;
                                        case "overtime_hours":
                                            cmd.Parameters["@work_units"].Value = Math.Round(Decimal.Parse(InputTable.Rows[i]["overtime_hours"].ToString().Trim(), System.Globalization.NumberStyles.Any), 4);
                                            cmd.Parameters["@scale_rate"].Value = "1.5";
                                            cmd.Parameters["@paid_rate"].Value = nUnitRate;
                                            break;
                                        case "show_overtime_hours":
                                            cmd.Parameters["@work_units"].Value = Math.Round(Decimal.Parse(InputTable.Rows[i]["overtime_hours"].ToString().Trim(), System.Globalization.NumberStyles.Any), 4);
                                            cmd.Parameters["@scale_rate"].Value = "1.5";
                                            cmd.Parameters["@paid_rate"].Value = nUnitRate;
                                            break;
                                        case "double_time_hours":
                                            cmd.Parameters["@work_units"].Value = Math.Round(Decimal.Parse(InputTable.Rows[i]["double_time_hours"].ToString().Trim(), System.Globalization.NumberStyles.Any), 4);
                                            cmd.Parameters["@scale_rate"].Value = "2.0";
                                            cmd.Parameters["@paid_rate"].Value = nUnitRate;
                                            break;
                                        default:
                                            cmd.Parameters["@scale_rate"].Value = "1.0";
                                            cmd.Parameters["@paid_rate"].Value = nUnitRate;
                                            break;
                                    }

                                    if (InputTable.Columns.Contains("CostCode"))
                                        cmd.Parameters["@cost_code"].Value = InputTable.Rows[i]["CostCode"].ToString().Trim();
                                    else if (InputTable.Columns.Contains("cost_code"))
                                        cmd.Parameters["@cost_code"].Value = InputTable.Rows[i]["cost_code"].ToString().Trim();
                                    else
                                        cmd.Parameters["@cost_code"].Value = "";


                                    if (InputTable.Columns.Contains("pay_period"))
                                    {
                                        if (String.IsNullOrEmpty(InputTable.Rows[i]["pay_period"].ToString().Trim()))
                                            cmd.Parameters["@pay_period"].Value = this.PayPeriod;
                                        else
                                            cmd.Parameters["@pay_period"].Value = InputTable.Rows[i]["pay_period"].ToString().Trim();
                                    }
                                    else if (InputTable.Columns.Contains("cpayperiod"))
                                    {
                                        if (String.IsNullOrEmpty(InputTable.Rows[i]["cpayperiod"].ToString().Trim()))
                                            cmd.Parameters["@pay_period"].Value = this.PayPeriod;
                                        else
                                            cmd.Parameters["@pay_period"].Value = InputTable.Rows[i]["cpayperiod"].ToString().Trim();
                                    }

                                    switch (cmd.Parameters["@scale_rate"].Value.ToString())
                                    {
                                        case "1":
                                            cmd.Parameters["@num_100_hrs"].Value = Math.Round(Decimal.Parse(InputTable.Rows[i][strPaymentField].ToString().Trim(), System.Globalization.NumberStyles.Any), 2);
                                            cmd.Parameters["@num_150_hrs"].Value = "0";
                                            cmd.Parameters["@num_200_hrs"].Value = "0";
                                            cmd.Parameters["@num_oth_hrs"].Value = "0";
                                            cmd.Parameters["@oth_multiplier"].Value = "0";
                                            break;
                                        case "1.5":
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@num_150_hrs"].Value = Math.Round(Decimal.Parse(InputTable.Rows[i][strPaymentField].ToString().Trim(), System.Globalization.NumberStyles.Any), 2);
                                            cmd.Parameters["@num_200_hrs"].Value = "0";
                                            cmd.Parameters["@num_oth_hrs"].Value = "0";
                                            cmd.Parameters["@oth_multiplier"].Value = "0";
                                            break;
                                        case "2":
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@num_150_hrs"].Value = "0";
                                            cmd.Parameters["@num_200_hrs"].Value = Math.Round(Decimal.Parse(InputTable.Rows[i][strPaymentField].ToString().Trim(), System.Globalization.NumberStyles.Any), 2);
                                            cmd.Parameters["@num_oth_hrs"].Value = "0";
                                            cmd.Parameters["@oth_multiplier"].Value = "0";
                                            break;
                                        default:
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@num_150_hrs"].Value = "0";
                                            cmd.Parameters["@num_200_hrs"].Value = "0";
                                            if (strPaymentField.Equals("premium_pay"))
                                            {
                                                String strDoubleTimeUnits = InputTable.Rows[i]["double_time_hours"].ToString().Trim();
                                                if (strDoubleTimeUnits.Length == 0)
                                                    cmd.Parameters["@num_oth_hrs"].Value = "1.0";
                                                else
                                                    cmd.Parameters["@num_oth_hrs"].Value = Math.Round(Decimal.Parse(strDoubleTimeUnits, System.Globalization.NumberStyles.Any), 2);
                                            }
                                            else
                                                cmd.Parameters["@num_oth_hrs"].Value = Math.Round(Decimal.Parse(InputTable.Rows[i][strPaymentField].ToString().Trim(), System.Globalization.NumberStyles.Any), 2);
                                            cmd.Parameters["@oth_multiplier"].Value = InputTable.Rows[i]["scale_rate"].ToString().Trim();
                                            break;
                                    }
                                    switch (strPaymentField)
                                    {
                                        case "Amount":
                                            break;
                                        case "Misc Pay":
                                        case "misc pay":
                                        case "Misc_Pay":
                                        case "misc_pay":
                                        case "misc_amount":
                                        case "Misc_Amount":
                                        case "miscellaneous_pay_taxable":
                                        case "miscellaneous_pay_nontaxable":
                                        case "miscellaneous pay":
                                        case "Miscellaneous Pay":
                                            cmd.Parameters["@paid_rate"].Value = nPaidAmount;
                                            cmd.Parameters["@misc_amount"].Value = nPaidAmount;
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            // cmd.Parameters["@earnings_code"].Value = "194";
                                            //cmd.Parameters["@earnings_code"].Value = strPaymentTypeField;
                                            break;
                                        case "Per Diem - Non Taxable":
                                        case "per_diem_nontaxable":
                                        case "PerDiemNon":
                                            
                                            if (InputTable.Columns.Contains(strPaymentField))
                                            {
                                                cmd.Parameters["@per_diem_amount"].Value = Math.Round(Decimal.Parse(InputTable.Rows[i][strPaymentField].ToString().Trim(), System.Globalization.NumberStyles.Any), 2);
                                                cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            }
                                            else
                                            {
                                                cmd.Parameters["@per_diem_amount"].Value = cmd.Parameters["@num_oth_hrs"].Value;
                                                cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            }
                                            cmd.Parameters["@paid_rate"].Value = cmd.Parameters["@per_diem_amount"].Value;
                                            cmd.Parameters["@misc_amount"].Value = "0";
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            // cmd.Parameters["@earnings_code"].Value = "194";
                                            //cmd.Parameters["@earnings_code"].Value = strPaymentTypeField;
                                            break;
                                        case "Per Diem-Taxable":
                                        case "per_diem_taxable":
                                        case "PerDiemTax":
                                            cmd.Parameters["@paid_rate"].Value = nUnitRate;
                                            cmd.Parameters["@per_diem_amount"].Value = nUnitRate;
                                            if (InputTable.Columns.Contains(strPaymentField))
                                            {
                                                cmd.Parameters["@per_diem_amount"].Value = Math.Round(Decimal.Parse(InputTable.Rows[i][strPaymentField].ToString().Trim(), System.Globalization.NumberStyles.Any), 2);
                                                cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            }
                                            else
                                            {
                                                cmd.Parameters["@per_diem_amount"].Value = cmd.Parameters["@num_oth_hrs"].Value;
                                                cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            }
                                            cmd.Parameters["@paid_rate"].Value = cmd.Parameters["@per_diem_amount"].Value;
                                            cmd.Parameters["@misc_amount"].Value = "0";
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            //cmd.Parameters["@earnings_code"].Value = "193";
                                            //cmd.Parameters["@earnings_code"].Value = strPaymentTypeField;
                                            break;
                                        case "Advance":
                                            cmd.Parameters["@paid_rate"].Value = nUnitRate;
                                            cmd.Parameters["@misc_amount"].Value = "0";
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            // cmd.Parameters["@earnings_code"].Value = "286";
                                            // cmd.Parameters["@earnings_code"].Value = strPaymentTypeField;
                                            break;
                                        case "Per-Diem Advance":
                                        case "PerDiemAdvance":
                                            cmd.Parameters["@paid_rate"].Value = nUnitRate;
                                            cmd.Parameters["@misc_amount"].Value = "0";
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            // cmd.Parameters["@earnings_code"].Value = "194";
                                            //cmd.Parameters["@earnings_code"].Value = strPaymentTypeField;
                                            break;
                                        case "Misc Deductions":
                                        case "MiscDeductions":
                                            cmd.Parameters["@paid_rate"].Value = nUnitRate;
                                            cmd.Parameters["@misc_amount"].Value = "0";
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            //cmd.Parameters["@earnings_code"].Value = strPaymentTypeField;
                                            break;
                                        case "Reimbursement":
                                        case "Reimb":
                                            cmd.Parameters["@paid_rate"].Value = nUnitRate;
                                            cmd.Parameters["@misc_amount"].Value = "0";
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            // cmd.Parameters["@earnings_code"].Value = "70";
                                            //cmd.Parameters["@earnings_code"].Value = strPaymentTypeField;
                                            break;
                                        case "401K":
                                            cmd.Parameters["@paid_rate"].Value = nUnitRate;
                                            cmd.Parameters["@misc_amount"].Value = "0";
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            //cmd.Parameters["@earnings_code"].Value = strPaymentTypeField;
                                            break;
                                        case "premium_pay":
                                            cmd.Parameters["@paid_rate"].Value = nUnitRate;
                                            cmd.Parameters["@misc_amount"].Value = "0";
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            // cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@work_units"].Value = nUnitRate;
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            //cmd.Parameters["@earnings_code"].Value = strPaymentTypeField;
                                            break;
                                        case "vacation_pay_amount":
                                            cmd.Parameters["@paid_rate"].Value = nPaidAmount;
                                            cmd.Parameters["@misc_amount"].Value = DBNull.Value;
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            //cmd.Parameters["@earnings_code"].Value = strPaymentTypeField;
                                            break;
                                        case "culinary_amount":
                                            cmd.Parameters["@paid_rate"].Value = nPaidAmount;
                                            cmd.Parameters["@misc_amount"].Value = DBNull.Value;
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            try
                                            {
                                                cmd.Parameters["@paid_rate"].Value = Math.Round((1.0 / 100.0) * Convert.ToDouble(InputTable.Rows[i]["culinary_amount"]) * Convert.ToDouble(InputTable.Rows[i]["insurance_rate"]), 2);
                                            }
                                            catch (Exception exFormat)
                                            {
                                                cmd.Parameters["@paid_rate"].Value = 0;
                                            }
                                            //cmd.Parameters["@earnings_code"].Value = strPaymentTypeField;
                                            break;
                                        case "blue_cross_insurance_amount":
                                            cmd.Parameters["@paid_rate"].Value = nPaidAmount;
                                            cmd.Parameters["@misc_amount"].Value = DBNull.Value;
                                            cmd.Parameters["@num_100_hrs"].Value = "0";
                                            cmd.Parameters["@work_units"].Value = "1";
                                            cmd.Parameters["@scale_rate"].Value = "1";
                                            cmd.Parameters["@num_oth_hrs"].Value = "1";
                                            cmd.Parameters["@oth_multiplier"].Value = "1";
                                            try
                                            {
                                                cmd.Parameters["@paid_rate"].Value = Math.Round((1.0 / 100.0) * Convert.ToDouble(InputTable.Rows[i]["blue_cross_insurance_amount"]) * Convert.ToDouble(InputTable.Rows[i]["insurance_rate"]), 2);
                                            }
                                            catch (Exception exFormat)
                                            {
                                                cmd.Parameters["@paid_rate"].Value = 0;
                                            }
                                            //cmd.Parameters["@earnings_code"].Value = strPaymentTypeField;
                                            break;

                                    }

                                    cmd.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                    cmd.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                                    cmd.Parameters["@update_user"].Value = nCapsPayUserId;
                                    cmd.Parameters["@id_contract"].Value = InputTable.Rows[i]["idContract"].ToString().Trim();


// 2014-01-22
                                    /*
                                    if ((UseWorkEndDate.Equals(true)) && InputTable.Columns.Contains("work_end_date"))
                                    {
                                        String strWorkEndDate = InputTable.Rows[i]["work_end_date"].ToString();
                                        cmd.Parameters["@work_end_date"].Value = InputTable.Rows[i]["work_end_date"].ToString();
                                    }
                                    if ((UseWeekStartDate.Equals(true)) && InputTable.Columns.Contains("week_start_date"))
                                    {
                                        String strWeekStartDate = InputTable.Rows[i]["week_start_date"].ToString();
                                        cmd.Parameters["@week_start_date"].Value = InputTable.Rows[i]["week_start_date"].ToString();
                                    }
                                     */

                                    if (UseWorkEndDate.Equals(true))
                                    {
                                        if (InputTable.Columns.Contains("work_end_date"))
                                        {
                                            cmd.Parameters["@work_end_date"].Value = InputTable.Rows[i]["work_end_date"].ToString();
                                        }
                                        else
                                            cmd.Parameters["@work_end_date"].Value = InputTable.Rows[i]["work_start_date"].ToString();
                                    }
                                    else
                                        cmd.Parameters["@work_end_date"].Value = DBNull.Value;
                                    if (UseWeekStartDate.Equals(true))
                                    {
                                        if (InputTable.Columns.Contains("week_start_date"))
                                        {
                                            cmd.Parameters["@week_start_date"].Value = InputTable.Rows[i]["week_start_date"].ToString();
                                        }
                                        else
                                            cmd.Parameters["@week_start_date"].Value = DBNull.Value;
                                    }
                                    else
                                        cmd.Parameters["@week_start_date"].Value = DBNull.Value;


                                    if ((strPaymentField.Equals("double_time_earnings")) && (nPaidAmount == 0))
                                    {
                                        // System.Console.WriteLine("double_time_earnings, nPaidAmount={0}", nPaidAmount);
                                    }
                                    else
                                    {
                                        cmd.Prepare();
                                        try
                                        {
                                            cmd.ExecuteNonQuery();
                                        }
                                        catch (Exception ex9)
                                        {
                                            System.Console.WriteLine("\r\n\r\n\r\n\r\n==============[ cmd.ExecuteNonQuery() :: failed on row #{0} of {1}, SSN={2}]=============\r\n\r\n\r\n\r\n", i, InputTable.Rows.Count, InputTable.Columns.Contains("ssn") ? InputTable.Rows[i]["ssn"].ToString() : "");
                                            System.Console.WriteLine(ex9.Message);
                                            System.Console.WriteLine(ex9.Source);
                                            System.Console.WriteLine(ex9.StackTrace);
                                            System.Console.WriteLine(ex9.InnerException);
                                            System.Console.WriteLine("\r\n\r\n\r\n\r\n==============[ parameters to follow]=============\r\n\r\n\r\n\r\n");
                                            for (int j = 0; j < cmd.Parameters.Count; j++)
                                            {
                                                System.Console.WriteLine("Parameter #{0}, name={1}, value={2}\n", j, cmd.Parameters[j].ParameterName.ToString(), cmd.Parameters[j].Value.ToString());
                                            }
                                            System.Console.WriteLine("\r\n==============[ parameters finished ]=============\r\n");
                                        }
                                    }
                                }
                            }
                        }
                    } // end for loop
                    cmd.Dispose();
                }
            }
            WriteConnection.Close();
            WriteConnection.Dispose();
            //                this.Text = oCaption;
            //            }
        }





        public void ImportTJJobTransToCapsPay()
        {
            ImportTJJobTransToCapsPay(this.JobNumber, this.TransactionNumber, true);

        }

        public void ImportTJJobTransToCapsPay(String strJobNo, String strTransNo, Boolean bPurgeLoadTable)
        {
            //            if (rbtnEmployees.Checked.Equals(true))
            //            {
            //                this.PostEmployeesToCapsPay();
            //            }
            //            else
            //            {
            String strQuery = "dbo.ExportJobTrans";
            DateTime dWorkStart;
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection SourceConnection = new System.Data.SqlClient.SqlConnection();
            if (SourceConnectionString.Trim().Length > 0)
            {
                SourceConnection.ConnectionString = SourceConnectionString;
            }
            else
            {
                if (this.SourceServer.Trim().Length == 0)
                {
                    SourceConnection.ConnectionString = appSettings.SourceConnectionString.Replace("{ds}", appSettings.SourceServer).Replace("{db}", appSettings.SourceDatabase).Replace("{uid}", appSettings.SourceUserId).Replace("{pwd}", appSettings.SourcePassword);
                }
                else
                {
                    SourceConnection.ConnectionString = appSettings.SourceConnectionString.Replace("{ds}", this.SourceServer.Trim()).Replace("{db}", this.SourceDatabase.Trim()).Replace("{uid}", this.SourceUserId.Trim()).Replace("{pwd}", this.SourcePassword);
                }
            }
            SourceConnection.Open();

            System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
            if (this.WriteServer.Trim().Length == 0)
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
            }
            else
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
            }

            WriteConnection.Open();

            int iWaitForOpenConnection = 0;
            while (SourceConnection.State != ConnectionState.Open)
            {
                iWaitForOpenConnection++;
                Thread.Sleep(1000);
                if (iWaitForOpenConnection > 10)
                {
                    break;
                }
            }
            iWaitForOpenConnection = 0;
            while (WriteConnection.State != ConnectionState.Open)
            {
                iWaitForOpenConnection++;
                Thread.Sleep(1000);
                if (iWaitForOpenConnection > 10)
                {
                    break;
                }
            }

            if ((SourceConnection.State != ConnectionState.Open) && (WriteConnection.State != ConnectionState.Open))
            {
                return;
            }
            else 
            {
                System.Data.SqlClient.SqlCommand cmdImport = new System.Data.SqlClient.SqlCommand();
                cmdImport.Connection = SourceConnection;
                cmdImport.CommandText = strQuery;
                cmdImport.CommandType = CommandType.StoredProcedure;
                cmdImport.Parameters.Add("@pJobNo", SqlDbType.Char, 10).Value = this.JobNumber;
                cmdImport.Parameters.Add("@pTransNo", SqlDbType.Char, 10).Value = this.TransactionNumber;
                if (InputTable == null)
                    InputTable = new DataTable();
                if (bPurgeLoadTable.Equals(true))
                    InputTable.Rows.Clear();
                System.Data.SqlClient.SqlDataReader reader = cmdImport.ExecuteReader();
                if (reader.HasRows)
                    InputTable.Load(reader);
                else
                    return;
                
                // System.Console.WriteLine("connection open\n");
                if (InputTable.Rows.Count > 0)
                {
                   System.Data.SqlClient.SqlCommand cmdExport = new System.Data.SqlClient.SqlCommand();
                    cmdExport.Connection = WriteConnection;
                    cmdExport.CommandText = "INSERT INTO vi_CAPSCSVInterface_timecard (idCAPSCSVInterface_batch, " +
                    "work_city, work_state, work_zip, work_country, work_start_date, " +
                    "ssn, work_department, work_division, project_gl, job_gl, " +
                    "union_code, earnings_code, performance_type, contract_name, " +
                    "worker_comp_type, paid_rate, scale_rate, cost_code, pay_period, " +
                    "work_units, num_100_hrs, num_150_hrs, num_200_hrs, num_oth_hrs, " +
                    "oth_multiplier, create_datetime, update_datetime, update_user, id_contract, work_address_1) " +
                    "VALUES (@idCAPSCSVInterface_batch, " +
                    "@work_city, @work_state, @work_zip, @work_country, @work_start_date, " +
                    "@ssn, @work_department, @work_division, @project_gl, @job_gl, " +
                    "@union_code, @earnings_code, @performance_type, @contract_name, " +
                    "@worker_comp_type, @paid_rate, @scale_rate, @cost_code, @pay_period, " +
                    "@work_units, @num_100_hrs, @num_150_hrs, @num_200_hrs, @num_oth_hrs, " +
                    "@oth_multiplier, @create_datetime, @update_datetime, @update_user, @id_contract, @work_address_1) ";

                    cmdExport.Parameters.Add("@idCAPSCSVInterface_batch", System.Data.SqlDbType.BigInt);
                    cmdExport.Parameters.Add("@work_address_1", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@work_city", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@work_state", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@work_zip", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@work_country", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@work_start_date", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@ssn", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@work_department", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@work_division", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@project_gl", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@job_gl", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@union_code", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@earnings_code", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@performance_type", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@contract_name", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@worker_comp_type", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@paid_rate", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@scale_rate", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@cost_code", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@pay_period", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@work_units", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@num_100_hrs", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@num_150_hrs", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@num_200_hrs", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@num_oth_hrs", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@oth_multiplier", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@create_datetime", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@update_datetime", System.Data.SqlDbType.VarChar);
                    cmdExport.Parameters.Add("@update_user", System.Data.SqlDbType.Int);
                    cmdExport.Parameters.Add("@id_contract", System.Data.SqlDbType.BigInt);
                    cmdExport.Prepare();
                    for (int i = 0; i < InputTable.Rows.Count; i++)
                    {
                        //this.Text = "Importing: " + (i + 1).ToString() + " of " + InputTable.Rows.Count.ToString() + " timecards";
                        //this.Refresh();
                        //Application.DoEvents();
                        cmdExport.Parameters["@idCAPSCSVInterface_batch"].Value = this.BatchId;
                        if (InputTable.Rows[i]["luseresstate"].ToString().Trim().StartsWith("1"))
                            cmdExport.Parameters["@work_address_1"].Value = InputTable.Rows[i]["ppempy_caddr"].ToString().Trim();
                        else
                            cmdExport.Parameters["@work_address_1"].Value = DBNull.Value;

                        if (InputTable.Rows[i]["luseresstate"].ToString().Trim().StartsWith("1"))
                        {
                            // 2013-06-27
                            //cmdExport.Parameters["@work_city"].Value = InputTable.Rows[i]["ppempy_ccity"].ToString().Trim();
                            cmdExport.Parameters["@work_city"].Value = InputTable.Rows[i]["work_city"].ToString().Trim();
                        }
                        else
                        {
                            cmdExport.Parameters["@work_city"].Value = InputTable.Rows[i]["work_city"].ToString().Trim();
                        }

                        if (InputTable.Rows[i]["luseresstate"].ToString().Trim().StartsWith("1"))
                        {
                            // 2013-06-27
                            //cmdExport.Parameters["@work_state"].Value = InputTable.Rows[i]["cresstate"].ToString().Trim();
                            cmdExport.Parameters["@work_state"].Value = InputTable.Rows[i]["work_state"].ToString().Trim();
                        }
                        else
                        {
                            cmdExport.Parameters["@work_state"].Value = InputTable.Rows[i]["work_state"].ToString().Trim();
                        }

                        // 2013-06-27 force to use tabled values
                        if (this.WorkZip.Trim().Length > 0)
                        {
                            if (InputTable.Rows[i]["luseresstate"].ToString().Trim().StartsWith("1"))
                            {
                                // 2013-06-27
                                // cmdExport.Parameters["@work_zip"].Value = InputTable.Rows[i]["ppempy_czip"].ToString().Trim();
                                cmdExport.Parameters["@work_zip"].Value = this.WorkZip;
                            }
                            else
                            {
                                cmdExport.Parameters["@work_zip"].Value = this.WorkZip;
                            }
                        }
                        else
                        {
                            if (InputTable.Rows[i]["luseresstate"].ToString().Trim().StartsWith("1"))
                            {
                                // 2013-06-27
                                // cmdExport.Parameters["@work_zip"].Value = InputTable.Rows[i]["ppempy_czip"].ToString().Trim();
                                cmdExport.Parameters["@work_zip"].Value = InputTable.Rows[i]["work_zip"].ToString().Trim();
                            }
                            else
                            {
                                cmdExport.Parameters["@work_zip"].Value = InputTable.Rows[i]["work_zip"].ToString().Trim();
                            }
                        }

                        cmdExport.Parameters["@work_country"].Value = "US";
                        dWorkStart = Convert.ToDateTime(InputTable.Rows[i]["work_start_date"].ToString());
                        cmdExport.Parameters["@work_start_date"].Value = dWorkStart.ToString("yyyy-MM-dd HH:mm:ss");
                        cmdExport.Parameters["@ssn"].Value = InputTable.Rows[i]["cssn"].ToString().Replace("-", "").Trim();
                        cmdExport.Parameters["@work_department"].Value = InputTable.Rows[i]["work_department"].ToString().Trim();
                        cmdExport.Parameters["@work_division"].Value = InputTable.Rows[i]["work_division"].ToString().Trim();
                        cmdExport.Parameters["@project_gl"].Value = InputTable.Rows[i]["project_gl"].ToString().Trim();
                        cmdExport.Parameters["@job_gl"].Value = InputTable.Rows[i]["job_gl"].ToString().Trim();
                        cmdExport.Parameters["@union_code"].Value = InputTable.Rows[i]["union_code"].ToString().Trim();
                        cmdExport.Parameters["@earnings_code"].Value = InputTable.Rows[i]["earnings_code"].ToString().Trim();
                        cmdExport.Parameters["@performance_type"].Value = InputTable.Rows[i]["performance_type"].ToString().Trim();
                        if (this.ContractName == null)
                        {
                            cmdExport.Parameters["@contract_name"].Value = InputTable.Rows[i]["contract_name"].ToString().Trim();
                        }
                        else
                        {
                            cmdExport.Parameters["@contract_name"].Value = this.ContractName;
                        }
                        
                        
                        cmdExport.Parameters["@worker_comp_type"].Value = InputTable.Rows[i]["worker_comp_type"].ToString().Trim();
                        cmdExport.Parameters["@paid_rate"].Value = InputTable.Rows[i]["paid_rate"].ToString().Trim();
                        cmdExport.Parameters["@scale_rate"].Value = InputTable.Rows[i]["scale_rate"].ToString().Trim();
                        cmdExport.Parameters["@cost_code"].Value = InputTable.Rows[i]["cost_code"].ToString().Trim();
                        cmdExport.Parameters["@pay_period"].Value = InputTable.Rows[i]["pay_period"].ToString().Trim();
                        cmdExport.Parameters["@work_units"].Value = InputTable.Rows[i]["work_units"].ToString().Trim();
                        switch (InputTable.Rows[i]["scale_rate"].ToString())
                        {
                            case "1":
                                cmdExport.Parameters["@num_100_hrs"].Value = InputTable.Rows[i]["work_units"].ToString().Trim();
                                cmdExport.Parameters["@num_150_hrs"].Value = "0";
                                cmdExport.Parameters["@num_200_hrs"].Value = "0";
                                cmdExport.Parameters["@num_oth_hrs"].Value = "0";
                                cmdExport.Parameters["@oth_multiplier"].Value = "0";
                                break;
                            case "1.5":
                                cmdExport.Parameters["@num_100_hrs"].Value = "0";
                                cmdExport.Parameters["@num_150_hrs"].Value = InputTable.Rows[i]["work_units"].ToString().Trim();
                                cmdExport.Parameters["@num_200_hrs"].Value = "0";
                                cmdExport.Parameters["@num_oth_hrs"].Value = "0";
                                cmdExport.Parameters["@oth_multiplier"].Value = "0";
                                break;
                            case "2":
                                cmdExport.Parameters["@num_100_hrs"].Value = "0";
                                cmdExport.Parameters["@num_150_hrs"].Value = "0";
                                cmdExport.Parameters["@num_200_hrs"].Value = InputTable.Rows[i]["work_units"].ToString().Trim();
                                cmdExport.Parameters["@num_oth_hrs"].Value = "0";
                                cmdExport.Parameters["@oth_multiplier"].Value = "0";
                                break;
                            default:
                                cmdExport.Parameters["@num_100_hrs"].Value = "0";
                                cmdExport.Parameters["@num_150_hrs"].Value = "0";
                                cmdExport.Parameters["@num_200_hrs"].Value = "0";
                                cmdExport.Parameters["@num_oth_hrs"].Value = InputTable.Rows[i]["work_units"].ToString().Trim();
                                cmdExport.Parameters["@oth_multiplier"].Value = InputTable.Rows[i]["scale_rate"].ToString().Trim();
                                break;
                        }
                        cmdExport.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                        cmdExport.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                        cmdExport.Parameters["@update_user"].Value = nCapsPayUserId;
                        cmdExport.Parameters["@id_contract"].Value = (this.ContractId == null) ? "0" : this.ContractId;
                        cmdExport.Prepare();
                        //System.Console.WriteLine(cmd.CommandText);
                        cmdExport.ExecuteNonQuery();
                    }
                    if (this.ContractName == null)
                    {
                        string strUpdateContracts = "UPDATE vi_CAPSCSVInterface_timecard " +
                                    " JOIN  hg_contract ON vi_CAPSCSVInterface_timecard.contract_name = hg_contract.am_contract_type " +
                                    " SET vi_CAPSCSVInterface_timecard.id_contract = hg_contract.idContract, " +
                                    " vi_CAPSCSVInterface_timecard.contract_name = hg_contract.contract_name " +
                                    " WHERE idCAPSCSVInterface_batch  =" + BatchId.Trim() + " ";
                       System.Data.SqlClient.SqlCommand cmdContractIdUpdate = new System.Data.SqlClient.SqlCommand();
                        cmdContractIdUpdate.CommandType = CommandType.Text;
                        cmdContractIdUpdate.CommandText = strUpdateContracts;
                        cmdContractIdUpdate.Connection = WriteConnection;
                        cmdContractIdUpdate.ExecuteNonQuery();
                    }
                    Status = "(" + InputTable.Rows.Count.ToString() + ") Timecards were copied from TJ to CapsPay";
                    cmdExport.Dispose();
                }
                
            }
            WriteConnection.Close();
            WriteConnection.Dispose();
            SourceConnection.Close();
            SourceConnection.Dispose();
            
                 
            //                this.Text = oCaption;
            //            }
        }

        
        
        public void ImportCSV(Boolean bFirstRowcontainsColumnNames)
        {
            /*
            try
            {
                StreamReader fInput;
                if (this.IsTimecardImport == true)
                    fInput = new StreamReader(this.TimecardImportFileName);
                else
                    fInput = new StreamReader(this.EmployeeImportFileName);
                
                CsvReader csv = new CsvReader(fInput, bFirstRowcontainsColumnNames);
                System.Console.Write(csv.FieldCount);
                InputTable = new DataTable();
                if (this.IsTimecardImport.Equals(true))
                    InputTable.TableName = "timecards";
                else if (!this.IsEmployeeImport.Equals(true))
                    InputTable.TableName = "spreadsheet";
                else
                    InputTable.TableName = "employees";
                InputTable.Load(csv);
                fInput.Close();
                if (this.IsTimecardImport.Equals(true))
                {
                    if (!ColumnExists(InputTable, "costcode"))
                    {
                        InputTable.Columns.Add("costcode", typeof(String));
                    }
                }
            }
            catch (Exception ex1)
            {
            }
             */
        }




        public DataTable GetClientList(string strNameFilter)
        {
            DataTable dtOutput = new DataTable();
            String strSQL = "SELECT idClient, Client_Name, am_customer_num FROM cl_client WHERE Deleted = 0 AND {filter} ORDER BY Client_Name; ";
 
            if (this.SchemaFormat.Equals("idColumnName"))
                strSQL = "SELECT idClient, Client_Name, am_customer_num FROM cl_client WHERE Deleted = 0 AND {filter} ORDER BY Client_Name; ";
            else
                strSQL = "SELECT Client_Id AS idClient , Client_Name, am_customer_num FROM CapsPay.cl_client WHERE Deleted = 0 AND {filter} ORDER BY Client_Name; ";
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            if (strNameFilter != null)
                strSQL = strSQL.Replace("{filter}", "Client_Name like '%" + strNameFilter + "%'");
            else
                strSQL = strSQL.Replace("AND {filter}", "");
            cmdRead.CommandText = strSQL;
            cmdRead.CommandType = CommandType.Text;
            //cmdRead.Parameters.Add("@filter", System.Data.SqlDbType.VarChar).Value = strNameFilter;
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            // System.Console.WriteLine("connection string={0}\n", ReadConnection.ConnectionString);
            // System.Console.WriteLine("command={0}\n", cmdRead.CommandText);
            if (reader.HasRows)
            {
                System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
            }
            dtOutput.Load(reader);
            ReadConnection.Close();
            cmdRead.Dispose();
            ReadConnection.Dispose();
            return (dtOutput);
        }


        public DataTable GetClientList(string strNameFilter, SearchOptions searchOption)
        {
            DataTable dtOutput= new DataTable();
            
            String strSQL = "SELECT idClient, Client_Name, am_customer_num FROM cl_client WHERE Deleted = 0 {filter} ORDER BY Client_Name; ";
            String strFilter = String.Empty;

            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "SELECT Client_Id as idClient, Client_Name, am_customer_num FROM capspay.cl_client WHERE Is_Deleted = 0 {filter} ORDER BY Client_Name; ";
            }


            if (searchOption == SearchOptions.BEGINS_WITH)
            {
                strFilter = " LIKE '{token}%' ";
            }
            else if (searchOption == SearchOptions.ENDS_WITH)
            {
                strFilter = " LIKE '%{token}' ";
            }
            else if (searchOption == SearchOptions.CONTAINS)
            {
                strFilter = " LIKE '%{token}%' ";
            }
            else
            {
                strFilter = " = '{token}' ";
            }
            strFilter = strFilter.Replace("{token}", strNameFilter);
            strSQL = strSQL.Replace("{filter}", " AND ( cl_client.Client_Name " + strFilter + " ) ");

            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            /*
            if (strNameFilter != null)
                strSQL = strSQL.Replace("{filter}", "Client_Name like '%" + strNameFilter + "%'");
            else
                strSQL = strSQL.Replace("AND {filter}", "");
            */
            cmdRead.CommandText = strSQL;
            cmdRead.CommandType = CommandType.Text;
            //cmdRead.Parameters.Add("@filter", System.Data.SqlDbType.VarChar).Value = strNameFilter;
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            // System.Console.WriteLine("connection string={0}\n", ReadConnection.ConnectionString);
            // System.Console.WriteLine("command={0}\n", cmdRead.CommandText);
            if (reader.HasRows)
            {
                System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
            }
            dtOutput.Load(reader);
            ReadConnection.Close();
            cmdRead.Dispose();
            ReadConnection.Dispose();
            return (dtOutput);
        }



        public DataTable GetClientProductionJobNumbersFromTimecards(DataTable dtTimecards)
        {
            DataTable dtCPJ = new DataTable();
            String strProjectGLColumn = String.Empty;

            if (m_ClientProductionJobNumbers != null)
            {
                dtCPJ.Clone();
            }
            else
            {
                dtCPJ.Columns.Add("idclient_prod_job_num", Type.GetType("System.Int32"));
                dtCPJ.Columns.Add("idClient", Type.GetType("System.Int32"));
                dtCPJ.Columns.Add("prod_job_num", Type.GetType("System.String"));
                dtCPJ.Columns.Add("description", Type.GetType("System.String"));
                dtCPJ.Columns.Add("Deleted", Type.GetType("System.Int32"));
                dtCPJ.Columns.Add("update_count", Type.GetType("System.Int32"));
                dtCPJ.Columns.Add("create_datetime", Type.GetType("System.String"));
                dtCPJ.Columns.Add("update_datetime", Type.GetType("System.String"));
                dtCPJ.Columns.Add("update_user", Type.GetType("System.String"));

            }
            if (dtTimecards.Columns.Contains("project_gl")) strProjectGLColumn = "project_gl";
            else if (dtTimecards.Columns.Contains("PRGL Job Code")) strProjectGLColumn = "PRGL Job Code";
            else if (dtTimecards.Columns.Contains("project")) strProjectGLColumn = "project";
            if ((!strProjectGLColumn.Equals(String.Empty)) && (dtCPJ.Columns.Contains("description")))
            { 
                for (int i = 0; i < dtTimecards.Rows.Count; i++)
                {
                    String strFilter = " description = '" + dtTimecards.Rows[i][strProjectGLColumn].ToString().Trim() + "' ";
                    DataRow[] drFound = dtCPJ.Select(strFilter);
                    if (drFound.Length == 0)
                    {
                        DataRow drNew = dtCPJ.NewRow();
                        drNew["idclient_prod_job_num"] = 0;
                        drNew["idClient"] = ClientId;
                        drNew["prod_job_num"] = "";
                        drNew["description"] = dtTimecards.Rows[i][strProjectGLColumn].ToString().Trim();
                        drNew["Deleted"] = 0;
                        drNew["update_count"] = 0;
                        drNew["create_datetime"] = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                        drNew["update_datetime"] = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                        drNew["update_user"] = this.GetCapsPayUserId();
                        dtCPJ.Rows.Add(drNew);
                        dtCPJ.AcceptChanges();
#if !(NO_INSERT)
                        AddClientProductionJobNumber(drNew);
#endif
                    }
                }
            }
            return dtCPJ;
        }


        public int Get_idClient_prod_job_num(int idClient, String strDescriptionToFind, out String strCPJNumber)
        {
            int nCapsPayUserId = GetCapsPayUserId();
            int nClientProductionJobNumberId = 0;
            strCPJNumber = String.Empty;

            if (strDescriptionToFind.Trim().Length == 0)
            {
                strCPJNumber = "";
                return 0;
            }



            if (this.MissingClientProductionJobNumbers == null)
            {
                if (this.ClientProductionJobNumbers == null)
                {
                    if (this.ClientId != null)
                        this.ClientProductionJobNumbers = this.GetClientProductionJobNumberList(this.ClientId);
                    else
                        this.ClientProductionJobNumbers = this.GetClientProductionJobNumberList(0);
                }
                this.MissingClientProductionJobNumbers = this.ClientProductionJobNumbers.Clone();
            }


            // String strSQL = "SELECT idclient_prod_job_num FROM cl_client_prod_job_num WHERE Deleted = 0 AND idClient = " + idClient.ToString() + " AND UPPER(description) ='" + strDescriptionToFind.ToUpper() + "'  ";
            String strSQL = String.Empty;
            // strSQL = "SELECT CAST(idclient_prod_job_num AS CHAR) idclient_prod_job_num FROM cl_client_prod_job_num WHERE Deleted = @Deleted AND idClient = @idClient AND description = @description ";
            // strSQL = "SELECT * FROM cl_client_prod_job_num  WHERE Deleted = '0' AND idClient = '" + this.ClientId + "' AND description = '" + strDescriptionToFind + "'";
            strSQL = "SELECT * FROM cl_client_prod_job_num  WHERE Deleted = 0 AND idClient = '" + this.ClientId + "' AND description = '" + strDescriptionToFind + "'";
            if (SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "SELECT * FROM CapsPay.cl_client_prod_job_num  WHERE Is_Deleted = 0 AND Client_Id = '" + this.ClientId + "' AND description = '" + strDescriptionToFind + "'";
            }

            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
            if (ReadConnection.State == ConnectionState.Open)
            {
                // System.Console.WriteLine("connection open\n");
               System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = ReadConnection;
                cmd.CommandText = strSQL;
                //cmd.Parameters.Add("@Deleted", System.Data.SqlDbType.Int).Value = 0;
                //cmd.Parameters.Add("@idClient", System.Data.SqlDbType.BigInt).Value = this.ClientId;
                //cmd.Parameters.Add("@description", System.Data.SqlDbType.VarChar).Value = strDescriptionToFind;
                cmd.Prepare();
                System.Console.WriteLine("cpj:\r\n{0}", strSQL);
                System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                if (reader.HasRows)
                {
                    while (reader.Read())
                    {
                        String strDeleted = String.Empty;
                        if (SchemaFormat.Equals("Column_Name_Id"))
                        {
                            strDeleted = reader["Is_Deleted"].ToString();
                        }
                        else
                        {
                            strDeleted = reader["Deleted"].ToString();
                        }
//                        if (strDeleted.Equals("0"))
//                        {
                            if (SchemaFormat.Equals("Column_Name_Id"))
                            {
                                nClientProductionJobNumberId = Convert.ToInt32(reader["client_prod_job_num_id"].ToString());
                            }
                            else
                            {
                                nClientProductionJobNumberId = Convert.ToInt32(reader["idclient_prod_job_num"].ToString());
                            }
                            strCPJNumber = reader["prod_job_num"].ToString();
//                        }
                    }

                }
                reader.Close();
                ReadConnection.Close();
            }
            return (nClientProductionJobNumberId);
        }




        public int Get_idClient_prod_job_num_original(int idClient, String strDescriptionToFind, out String strCPJNumber)
        {
            int nClientProductionJobNumberId = 0;
            DataTable dtOutput = new DataTable();
            // String strSQL = "SELECT idclient_prod_job_numion) AS description, Deleted, update_count, create_datetime, update_datetime, update_user FROM cl_client_prod_job_num WHERE Deleted = 0 AND idClient = " + idClient.ToString() + " AND description ='" + strDescriptionToFind.ToUpper() + "'  ORDER BY prod_job_num, description ";
            if (strDescriptionToFind.Trim().Length == 0)
            {
                strCPJNumber = "";
                return 0;
            }

            String strSQL = "SELECT idclient_prod_job_num FROM cl_client_prod_job_num WHERE Deleted = 0 AND idClient = " + idClient.ToString() + " AND UPPER(description) ='" + strDescriptionToFind.ToUpper() + "'  ";
            int nCapsPayUserId = GetCapsPayUserId();
            System.Console.WriteLine(strSQL);
            strCPJNumber = String.Empty;
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }
            System.Console.WriteLine(strSQL);
            if (this.MissingClientProductionJobNumbers == null)
            {
                if (this.ClientProductionJobNumbers == null)
                {
                    if (this.ClientId != null)
                        this.ClientProductionJobNumbers = this.GetClientProductionJobNumberList(this.ClientId);
                    else
                        this.ClientProductionJobNumbers = this.GetClientProductionJobNumberList(0);
                }
                this.MissingClientProductionJobNumbers = this.ClientProductionJobNumbers.Clone();
            }
            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            cmdRead.CommandText = strSQL;
            System.Console.WriteLine(strSQL);
            cmdRead.CommandType = CommandType.Text;
            cmdRead.Prepare();
            
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            DataTable dtResults = new DataTable();
            dtResults.Load(reader);
            System.Console.WriteLine("rows=", dtResults.Rows.Count);
            //System.Console.WriteLine("rows affected: {0}", reader.RecordsAffected.ToString());
//            if (reader.Read())
//            {
                if (reader.HasRows)
                {
                    System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
                    while (reader.Read())
                    {
                        nClientProductionJobNumberId = Convert.ToInt32(reader["idclient_prod_job_num"].ToString());
                        strCPJNumber = reader["prod_job_num"].ToString();
                    }
                }
//            }
            else
            {
                // 2013-12-31
                // String strNextCPJ = (this.ClientProductionJobNumbers.Rows.Count + 1).ToString();

                DataRow drNew = MissingClientProductionJobNumbers.NewRow();
                drNew["idclient_prod_job_num"] = MissingClientProductionJobNumbers.Rows.Count;
                drNew["idClient"] = idClient;
                drNew["prod_job_num"] = this.GetNextClientProductionJobNumber(idClient); // 2013-12-30: this needs to be an autoincrement field
                drNew["description"] = strDescriptionToFind;
                drNew["Deleted"] = 0;
                drNew["update_count"] = 0;
                drNew["create_datetime"] = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                drNew["update_datetime"] = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                drNew["update_user"] = this.GetCapsPayUserId();
                MissingClientProductionJobNumbers.Rows.Add(drNew);
                MissingClientProductionJobNumbers.AcceptChanges();

                DataRow drNew2 = ClientProductionJobNumbers.NewRow();
                drNew2["idclient_prod_job_num"] = ClientProductionJobNumbers.Rows.Count;
                drNew2["idClient"] = idClient;
                drNew2["prod_job_num"] = drNew["prod_job_num"]; // 2013-12-30: this needs to be an autoincrement field
                drNew2["description"] = strDescriptionToFind;
                drNew2["Deleted"] = 0;
                drNew2["update_count"] = 0;
                drNew2["create_datetime"] = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                drNew2["update_datetime"] = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                drNew2["update_user"] = this.GetCapsPayUserId();
                try
                {
                    ClientProductionJobNumbers.Rows.Add(drNew2);
                }
                catch (Exception ex99)
                {
                    System.Console.WriteLine("caught error:  ClientProductionJobNumbers.Rows.Add(drNew2)");
                    System.Console.WriteLine(ex99.Message.ToString());
                    System.Console.WriteLine(ex99.Message);
                    System.Console.WriteLine(ex99.Source);
                    System.Console.WriteLine(ex99.StackTrace);

                }
                try
                {
                    ClientProductionJobNumbers.AcceptChanges();
                }
                catch (Exception ex99)
                {
                    System.Console.WriteLine("caught error:  ClientProductionJobNumbers.AcceptChanges()");
                    System.Console.WriteLine(ex99.Message.ToString());
                    System.Console.WriteLine(ex99.Source);
                    System.Console.WriteLine(ex99.StackTrace);

                }
                SaveClientProductionJobNumber(idClient, drNew["prod_job_num"].ToString(), strDescriptionToFind);
            }
            dtOutput.Load(reader);
            ReadConnection.Close();
            cmdRead.Dispose();
            ReadConnection.Dispose();
            return (nClientProductionJobNumberId);
        }



        public int Get_idClient_prod_job_num(int idClient, ref String strCPJDescription, String strCPJNumber)
        {
            int nClientProductionJobNumberId = 0;
            DataTable dtOutput = new DataTable();
            String strSQL = "SELECT idclient_prod_job_num, idClient, prod_job_num, description, Deleted, update_count, create_datetime, update_datetime, update_user FROM cl_client_prod_job_num WHERE Deleted = 0 AND idClient = " + idClient.ToString() + " AND prod_job_num ='" + strCPJNumber + "'  ORDER BY prod_job_num, description ";
            if (SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "SELECT client_prod_job_num_id, Client_id, prod_job_num, description, Is_Deleted, update_count, created_on, updated_on, updated_by FROM CapsPay.cl_client_prod_job_num WHERE Is_Deleted = 0 AND Client_Id = " + idClient.ToString() + " AND prod_job_num ='" + strCPJNumber + "'  ORDER BY prod_job_num, description ";
            }
            int nCapsPayUserId = GetCapsPayUserId();

            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            cmdRead.CommandText = strSQL;
            cmdRead.CommandType = CommandType.Text;
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            if (reader.HasRows)
            {
                System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
                while (reader.Read())
                {
                    if (SchemaFormat.Equals("Column_Name_Id"))
                        nClientProductionJobNumberId = Convert.ToInt32(reader["client_prod_job_num_id"].ToString());
                    else 
                        nClientProductionJobNumberId = Convert.ToInt32(reader["idclient_prod_job_num"].ToString());
                    strCPJDescription = reader["description"].ToString();
                }
            }
            dtOutput.Load(reader);
            ReadConnection.Close();
            cmdRead.Dispose();
            ReadConnection.Dispose();
            return (nClientProductionJobNumberId);
        }

        public DataTable GetClientProductionJobNumberList(String strIdClient)
        {
            int idClient = 0;
            try
            {
                idClient = Convert.ToInt32(strIdClient);
            }
            catch (Exception ex1)
            {
                idClient = 0;
            }
            return (GetClientProductionJobNumberList(idClient));
        }


        public DataTable GetClientProductionJobNumberList(int idClient)
        {
            DataTable dtOutput = new DataTable();
            String strSQL = "SELECT idclient_prod_job_num, idClient, prod_job_num, description, Deleted, update_count, create_datetime, update_datetime, update_user FROM cl_client_prod_job_num WHERE Deleted = 0 AND idClient = " + idClient.ToString() + "  ORDER BY prod_job_num, description ";
            if (SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "SELECT client_prod_job_num_id, Client_Id, prod_job_num, description, Is_Deleted, update_count, created_on, updated_on, updated_by FROM CapsPay.cl_client_prod_job_num WHERE Is_Deleted = 0 AND Client_Id = " + idClient.ToString() + "  ORDER BY prod_job_num, description ";
            }
            System.Console.WriteLine(strSQL);
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            cmdRead.CommandText = strSQL;
            cmdRead.CommandType = CommandType.Text;
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            if (reader.HasRows)
            {
                //System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
            }
            dtOutput.Load(reader);
            ReadConnection.Close();
            cmdRead.Dispose();
            ReadConnection.Dispose();
            this.ClientProductionJobNumbers = dtOutput.Copy();
            return (dtOutput);
        }

        public DataTable GetContractList(string strFieldToSearch, string strSearchToken, SearchOptions searchOption)
        {

            if (strFieldToSearch.Equals("Client Name")) strFieldToSearch = "cl_client.Client_Name";
            else if (strFieldToSearch.Equals("Contract Name")) strFieldToSearch = "hg_contract.contract_name";
            else if (strFieldToSearch.Equals("Contract Type")) strFieldToSearch = "cl_project.contract_type";
            else if (strFieldToSearch.Equals("Project Name")) strFieldToSearch = "cl_project.Proj_Name";


            DataTable dtOutput = new DataTable();
            // original select: SELECT SELECT idProject, idClient, Proj_Name, job_number FROM cl_project WHERE Deleted = 0 AND @filter ORDER BY Proj_Name
            //String strSQL = "SELECT cl_client.idClient, cl_client.Client_Name, cl_project.idProject, cl_project.Proj_Name, cl_project.job_number FROM cl_project JOIN cl_client ON cl_project.idClient = cl_client.idClient WHERE cl_project.Deleted=0 and cl_client.Deleted = 0 @filter ORDER BY Client_Name, Proj_Name, job_number; ";
/*
            String strSQL = "SELECT DISTINCT cl_client.idClient, cl_client.Client_Name, cl_project.idProject, " +
                            " cl_project.Proj_Name, cl_project.job_number, cl_project.am_job_num, " +
                            " cl_project.contract_type, cl_project.wcomp_type_code " +
                            " FROM cl_project " +
                            " JOIN cl_client ON cl_project.idClient = cl_client.idClient " +
                            " JOIN cl_client_contract ON cl_client_contract.idClient = cl_client.idClient " +
                            " WHERE cl_project.Deleted=0 and cl_client.Deleted = 0 {filter} ORDER BY Client_Name, Proj_Name, job_number ";
*/

                        String strSQL = "SELECT cl_client.idClient, cl_client.am_customer_num as 'Customer #', cl_client.Client_Name, cl_project.idProject, " +
                                         "cl_project.Proj_Name, cl_project.job_number, cl_project.am_job_num, " +
                                         "cl_project.contract_type, cl_project.wcomp_type_code, " +
                                         "cl_client_contract.idContract, hg_contract.contract_name, hg_contract.am_contract_type, cl_client.time_card_sow, cl_client.ideor " +
                                         "FROM cl_project " +
                                         "JOIN cl_client ON cl_project.idClient = cl_client.idClient " +
                                         "JOIN cl_client_contract ON cl_client_contract.idClient = cl_client.idClient " +
                                         "JOIN hg_contract ON cl_client_contract.idContract = hg_contract.idContract " +
                                         "WHERE cl_project.Deleted=0 AND " +
                                         "cl_client.Deleted = 0 AND " +
                                         "cl_client_contract.Deleted = 0 AND " +
                                         "hg_contract.Deleted = 0 " +
                                         "  {filter} " +
                                         "ORDER BY cl_client.Client_Name, cl_project.Proj_Name, hg_contract.contract_name ";

                        if (this.SchemaFormat.Equals("Column_Name_Id"))
                        {
                            strSQL = "SELECT cl_client.Client_Id, cl_client.am_customer_num as 'Customer #', cl_client.Client_Name, cl_project.Project_Id, " +
                                             "cl_project.Proj_Name, cl_project.job_number, cl_project.am_job_num, " +
                                             "hg_contract_type.contract_type, cl_project.wcomp_type_code, " +
                                             "cl_client_contract.Contract_Id, hg_contract.contract_name, hg_contract.am_contract_type, cl_client.time_card_sow, cl_client.Eor_Id " +
                                             "FROM CapsPay.cl_project " +
                                             "JOIN CapsPay.cl_client ON cl_project.Client_Id = cl_client.Client_Id " +
                                             "JOIN CapsPay.cl_client_contract ON cl_client_contract.Client_Id = cl_client.Client_Id " +
                                             "JOIN CapsPay.hg_contract ON cl_client_contract.Contract_Id = hg_contract.Contract_Id " +
                                             "JOIN CapsPay.hg_contract_type ON Hg_Contract_Type.Contract_Type_Id = Cl_Project.Contract_Type_Id " +
                                             "WHERE cl_project.Is_Deleted=0 AND " +
                                             "cl_client.Is_Deleted = 0 AND " +
                                             "cl_client_contract.Is_Deleted = 0 AND " +
                                             "hg_contract.Is_Deleted = 0 AND " +
                                             "hg_contract_type.Is_Deleted = 0 " +
                                             "  {filter} " +
                                             "ORDER BY cl_client.Client_Name, cl_project.Proj_Name, hg_contract.contract_name ";


                        }


            String strFilter = String.Empty;
            if (searchOption == SearchOptions.BEGINS_WITH)
            {
                strFilter = strFieldToSearch + " LIKE '{token}%' ";
            }
            else if (searchOption == SearchOptions.ENDS_WITH)
            {
                strFilter = strFieldToSearch + " LIKE '%{token}' ";
            }
            else if (searchOption == SearchOptions.CONTAINS)
            {
                strFilter = strFieldToSearch + " LIKE '%{token}%' ";
            }
            else
            {
                strFilter = strFieldToSearch + " = '{token}' ";
            }

            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            if (strSearchToken != null)
            {
                strFilter = strFilter.Replace("{token}", strSearchToken);
                // strSQL = strSQL.Replace("{filter}", " AND ( cl_client.Client_Name " + strFilter + " ) ");
            }
            else
            {
                if (strSearchToken != null)
                {
                    strFilter = strFilter.Replace("{token}", strSearchToken);
                    // strSQL = strSQL.Replace("{filter}", " AND ( Proj_Name " + strFilter + " )");
                }
                else
                {
                    if (strSearchToken != null)
                    {
                        strFilter = strFilter.Replace("{token}", strSearchToken);
                        // strSQL = strSQL.Replace("{filter}", " AND ( am_job_num " + strFilter + " ) ");
                    }
                    else
                    {
                        strSQL = strSQL.Replace("{filter}", "");
                    }
                }
            }

            // System.Console.WriteLine("\n\n{0}\n\n", strSQL);
            strSQL = strSQL.Replace("{filter}", " and " + strFilter);
            // System.Console.WriteLine("\n\n{0}\n\n", strSQL);
            cmdRead.CommandText = strSQL;
            cmdRead.CommandType = CommandType.Text;
            //cmdRead.Parameters.Add("@filter", System.Data.SqlDbType.VarChar).Value = strNameFilter;
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            // System.Console.WriteLine("connection string={0}\n", ReadConnection.ConnectionString);
            // System.Console.WriteLine("command={0}\n", cmdRead.CommandText);
            if (reader.HasRows)
            {
                System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
            }
            dtOutput.Load(reader);
            ReadConnection.Close();
            cmdRead.Dispose();
            ReadConnection.Dispose();
            return (dtOutput);
        }


        public String GetCostCodeFromDescription(String strCostCodeDescription)
        {
            DataTable dtOutput = new DataTable();
            String strClientCostGroup = "SELECT ";
           // String strSQL = "SELECT * FROM cc_cost_group_detail WHERE description = '{description}'";

            String strSQL = "  SELECT cc_cost_group_detail.idcost_code, cc_cost_code.tk1_val, " + 
	            " cl_client.idcost_group, cc_cost_group.cost_group, cc_cost_group_detail.description " + 
                " FROM cl_client JOIN cc_cost_group ON cl_client.idcost_group = cc_cost_group.idcost_group  " + 
                " JOIN cc_cost_group_detail ON cc_cost_group_detail.idcost_group = cc_cost_group.idcost_group " + 
                " JOIN cc_cost_code ON cc_cost_group_detail.idcost_code = cc_cost_code.idcost_code " + 
                " WHERE cl_client.idClient={client_id}  " + 
	            " AND cc_cost_group_detail.description = '{cost_code_description}'  ";

            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "  SELECT cc_cost_group_detail.cost_code_id, cc_cost_code.tk1_val, " +
                " cl_client.cost_group_id, cc_cost_group.cost_group, cc_cost_group_detail.description " +
                " FROM CapsPay.cl_client JOIN CapsPay.cc_cost_group ON cl_client.cost_group_id = cc_cost_group.cost_group_id  " +
                " JOIN CapsPay.cc_cost_group_detail ON cc_cost_group_detail.cost_group_id = cc_cost_group.cost_group_id " +
                " JOIN CapsPay.cc_cost_code ON cc_cost_group_detail.cost_code_id = cc_cost_code.cost_code_id " +
                " WHERE cl_client.Client_Id={client_id}  " +
                " AND cc_cost_group_detail.description = '{cost_code_description}'  ";

            }

            String strCostCode = String.Empty;
            // System.Console.WriteLine(strSQL);
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            
            strSQL = strSQL.Replace("{cost_code_description}",  strCostCodeDescription) ;
            strSQL = strSQL.Replace("{client_id}",  this.ClientId) ;
            System.Console.WriteLine("cost code lookup:\r\n{0}\r\n\r\n", strSQL);
            cmdRead.CommandText = strSQL ;
            cmdRead.CommandType = CommandType.Text;
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            if (reader.HasRows)
            {
                System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
                while(reader.Read())
                {
                    strCostCode = reader["tk1_val"].ToString();
                }
            }
            dtOutput.Load(reader);
            ReadConnection.Close();
            cmdRead.Dispose();
            ReadConnection.Dispose();
            // this.ClientProductionJobNumbers = dtOutput.Copy();
            return (strCostCode);
        }



        public DataTable GetCostGroup(ref int idClient)
        {
            DataTable dtOutput = new DataTable();
            String strClientCostGroup = "SELECT * FROM cc_cost_group_detail WHERE idClient = @idClient ";
            String strSQL = "SELECT * FROM cc_cost_group_detail WHERE idClient = @idClient ";

            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strClientCostGroup = "SELECT * FROM CapsPay.cc_cost_group_detail WHERE Client_Id = @idClient ";
                strSQL = "SELECT * FROM CapsPay.cc_cost_group_detail WHERE Client_Id = @idClient ";
            }
            String strCostCode = String.Empty;


            System.Console.WriteLine(strSQL);
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            cmdRead.CommandText = strSQL;
            cmdRead.CommandType = CommandType.Text;
            if (idClient != 0)
            {
                try 
                {
                    idClient = Convert.ToInt32(ClientId);
                    cmdRead.Parameters.Add("@idClient", System.Data.SqlDbType.Int).Value = idClient;
                    cmdRead.Prepare();
                    System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
                    if (reader.HasRows)
                    {
                        System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
                    }
                    dtOutput.Load(reader);
                    ReadConnection.Close();
                    cmdRead.Dispose();
                    ReadConnection.Dispose();
                }
                catch (Exception ex99)
                {
                    System.Console.WriteLine("error: GetCostGroup:  {}\n", ex99.StackTrace.ToString());
                }
            }
            this.DefaultCostGroupSettings = dtOutput.Copy();
            return (dtOutput);
        }


        public DataTable GetIncomingInterfaceColumnMapping(string strInterfaceId)
        {
            DataTable dtOutput = new DataTable();
            String strSQL = "SELECT * FROM vi_incoming_interface_column_mapping WHERE idIncoming_interface = '" + strInterfaceId.Trim() + "' ORDER BY column_name_in ";
            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "SELECT * FROM CapsPay.vi_incoming_interface_column_mapping WHERE Incoming_interface_Id = '" + strInterfaceId.Trim() + "' ORDER BY column_name_in ";
            }
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            cmdRead.CommandText = strSQL;
            cmdRead.CommandType = CommandType.Text;
            //cmdRead.Parameters.Add("@filter", System.Data.SqlDbType.VarChar).Value = strNameFilter;
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            // System.Console.WriteLine("connection string={0}\n", ReadConnection.ConnectionString);
            // System.Console.WriteLine("command={0}\n", cmdRead.CommandText);
            if (reader.HasRows)
            {
                System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
            }
            dtOutput.Load(reader);
            ReadConnection.Close();
            cmdRead.Dispose();
            ReadConnection.Dispose();
            return (dtOutput);
        }


        public DataTable GetIncomingInterfaceFormatsAvailableList()
        {
            DataTable dtOutput = new DataTable();
            String strSQL = "SELECT idIncoming_interface, description, sort_order FROM vi_incoming_interface ORDER BY sort_order, description, idIncoming_interface";
            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "SELECT Incoming_interface_Id AS idIncoming_interface, description, sort_order FROM CapsPay.vi_incoming_interface ORDER BY sort_order, description, Incoming_interface_Id";
            }

            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            cmdRead.CommandText = strSQL;
            cmdRead.CommandType = CommandType.Text;
            //cmdRead.Parameters.Add("@filter", System.Data.SqlDbType.VarChar).Value = strNameFilter;
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            // System.Console.WriteLine("connection string={0}\n", ReadConnection.ConnectionString);
            // System.Console.WriteLine("command={0}\n", cmdRead.CommandText);
            if (reader.HasRows)
            {
                System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
            }
            dtOutput.Load(reader);
            ReadConnection.Close();
            cmdRead.Dispose();
            ReadConnection.Dispose();
            return (dtOutput);
        }



        public DataTable GetDefaultInterfaceFormatSettings(String strInterfaceFormat)
        {
            DataTable dtOutput = new DataTable();
            String strSQL = "SELECT * FROM vi_incoming_interface WHERE idIncoming_interface = '" + strInterfaceFormat.Trim() + "' ";
            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "SELECT * FROM CapsPay.vi_incoming_interface WHERE Incoming_interface_Id = '" + strInterfaceFormat.Trim() + "' ";
            }
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            cmdRead.CommandText = strSQL;
            cmdRead.CommandType = CommandType.Text;
            //cmdRead.Parameters.Add("@filter", System.Data.SqlDbType.VarChar).Value = strNameFilter;
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            // System.Console.WriteLine("connection string={0}\n", ReadConnection.ConnectionString);
            // System.Console.WriteLine("command={0}\n", cmdRead.CommandText);
            if (reader.HasRows)
            {
                System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
            }
            dtOutput.Load(reader);
            ReadConnection.Close();
            cmdRead.Dispose();
            ReadConnection.Dispose();
            DefaultInterfaceFormatSettings = dtOutput.Copy();
            return (dtOutput);
        }

        public string GetNextClientProductionJobNumber(int idClient)
        {
            int nclient_prod_job_id = 0;
            
            // string strSQL = "SELECT idSecurity_user FROM sys_security_user WHERE user_id = @UserId;";
            String strSQL = "SELECT COUNT(*) AS cpj_count, ISNULL(MAX(CAST(prod_job_num AS INT)), 0) prod_job_num FROM cl_client_prod_job_num WHERE idclient=" + idClient.ToString();
            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "SELECT COUNT(*) AS cpj_count, ISNULL(MAX(CAST(prod_job_num AS INT)), 0) prod_job_num FROM CapsPay.cl_client_prod_job_num WHERE Client_Id =" + idClient.ToString();
            }
            System.Console.WriteLine("GetNextClientProductionJobNumber: {0}", strSQL);
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
            if (ReadConnection.State == ConnectionState.Open)
            {
                // System.Console.WriteLine("connection open\n");
               System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = ReadConnection;
                cmd.CommandText = strSQL;
                System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                if (reader.HasRows)
                {
                    DataTable dtCPJ = new DataTable();
                    dtCPJ.Load(reader);
                    
                    if (dtCPJ.Rows.Count == 0)
                    {
                        nclient_prod_job_id = 0;
                    }
                    else
                    {
                        int nCPJCount = 0;
                        try
                        {
                            nCPJCount = Convert.ToInt32(dtCPJ.Rows[0]["cpj_count"].ToString().Trim());
                        }
                        catch (Exception exInner)
                        {
                            nCPJCount = -1;
                            nclient_prod_job_id = 0;
                            System.Console.WriteLine(exInner.Message);
                            System.Console.WriteLine(exInner.StackTrace);
                        }

                        if (String.IsNullOrEmpty(dtCPJ.Rows[0]["prod_job_num"].ToString()))
                            nclient_prod_job_id = -1;
                        else
                        {
                            String strCPJ = dtCPJ.Rows[0]["prod_job_num"].ToString().Trim();
                            try
                            {
                                nclient_prod_job_id = Convert.ToInt32(strCPJ) + 1;
                            }
                            catch (Exception exInner)
                            {
                                nclient_prod_job_id = 1;
                                System.Console.WriteLine(exInner.Message);
                                System.Console.WriteLine(exInner.StackTrace);
                            }
                        }
                    }

                }
                reader.Close();
                ReadConnection.Close();
            }
            return (nclient_prod_job_id.ToString());
        }




        public DataTable GetProjectList(string strClientName, string strProjectName, string strJobNumber, SearchOptions searchOption)
        {

            DataTable dtOutput = new DataTable();
            // original select: SELECT SELECT idProject, idClient, Proj_Name, job_number FROM cl_project WHERE Deleted = 0 AND @filter ORDER BY Proj_Name
            //String strSQL = "SELECT cl_client.idClient, cl_client.Client_Name, cl_project.idProject, cl_project.Proj_Name, cl_project.job_number FROM cl_project JOIN cl_client ON cl_project.idClient = cl_client.idClient WHERE cl_project.Deleted=0 and cl_client.Deleted = 0 @filter ORDER BY Client_Name, Proj_Name, job_number; ";
            
            String strSQL = "SELECT DISTINCT cl_client.idClient, cl_client.Client_Name, cl_project.idProject, " +
                            " cl_project.Proj_Name, cl_project.job_number, cl_project.am_job_num, " +
                            " cl_project.contract_type, cl_project.wcomp_type_code, cl_client.time_card_sow " + 
                            " FROM cl_project " +
                            " JOIN cl_client ON cl_project.idClient = cl_client.idClient " +
                            " JOIN cl_client_contract ON cl_client_contract.idClient = cl_client.idClient " +
                            " WHERE cl_project.Deleted=0 and cl_client.Deleted = 0 {filter} ORDER BY Client_Name, Proj_Name, job_number ";

            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "SELECT DISTINCT cl_client.Client_Id, cl_client.Client_Name, cl_project.Project_Id, " +
                                " cl_project.Proj_Name, cl_project.job_number, cl_project.am_job_num, " +
                                " cl_project.contract_type, cl_project.wcomp_type_code, cl_client.time_card_sow " +
                                " FROM CapsPay.cl_project " +
                                " JOIN CapsPay.cl_client ON cl_project.Client_Id = cl_client.Client_Id " +
                                " JOIN CapsPay.cl_client_contract ON cl_client_contract.Client_Id = cl_client.Client_Id " +
                                " WHERE cl_project.Is_Deleted=0 and cl_client.Is_Deleted = 0 {filter} ORDER BY Client_Name, Proj_Name, job_number ";
            }

            
/*
            String strSQL = "SELECT cl_client.idClient, cl_client.Client_Name, cl_project.idProject, " +
                             "cl_project.Proj_Name, cl_project.job_number, cl_project.am_job_num, " +
                             "cl_project.contract_type, cl_project.wcomp_type_code, " +
                             "cl_client_contract.idContract, hg_contract.contract_name, hg_contract.am_contract_type " +
                             "FROM cl_project " +
                             "JOIN cl_client ON cl_project.idClient = cl_client.idClient " +
                             "JOIN cl_client_contract ON cl_client_contract.idClient = cl_client.idClient " +
                             "JOIN hg_contract ON cl_client_contract.idContract = hg_contract.idContract " +
                             "WHERE cl_project.Deleted=0 AND " +
                             "cl_client.Deleted = 0 AND " +
                             "cl_client_contract.Deleted = 0 AND " +
                             "hg_contract.Deleted = 0 " +
                             "  {filter} " +
                             "ORDER BY cl_client.Client_Name, cl_project.Proj_Name, hg_contract.contract_name ";
 */
            String strFilter = String.Empty;
            if (searchOption == SearchOptions.BEGINS_WITH)
            {
                strFilter = " LIKE '{token}%' ";
            }
            else if (searchOption == SearchOptions.ENDS_WITH)
            {
                strFilter = " LIKE '%{token}' ";
            }
            else if (searchOption == SearchOptions.CONTAINS)
            {
                strFilter = " LIKE '%{token}%' ";
            }
            else 
            {
                strFilter = " = '{token}' ";
            }

            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            if (strClientName != null)
            {
                strFilter = strFilter.Replace("{token}", strClientName);
                strSQL = strSQL.Replace("{filter}", " AND ( cl_client.Client_Name " + strFilter + " ) ");
            }
            else
            {
                if (strProjectName != null)
                {
                    strFilter = strFilter.Replace("{token}", strProjectName);
                    strSQL = strSQL.Replace("{filter}", " AND ( Proj_Name " + strFilter + " )");
                }
                else
                {
                    if (strJobNumber != null)
                    {
                        strFilter = strFilter.Replace("{token}", strJobNumber);
                        strSQL = strSQL.Replace("{filter}", " AND ( am_job_num " + strFilter + " ) ");
                    }
                    else
                    {
                        strSQL = strSQL.Replace("{filter}", "");
                    }
                }
            }
            cmdRead.CommandText = strSQL;
            cmdRead.CommandType = CommandType.Text;
            //cmdRead.Parameters.Add("@filter", System.Data.SqlDbType.VarChar).Value = strNameFilter;
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            // System.Console.WriteLine("connection string={0}\n", ReadConnection.ConnectionString);
            // System.Console.WriteLine("command={0}\n", cmdRead.CommandText);
            if (reader.HasRows)
            {
                System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
            }
            dtOutput.Load(reader);
            ReadConnection.Close();
            cmdRead.Dispose();
            ReadConnection.Dispose();
            return (dtOutput);
        }

        public DataTable FixEmployeeSSN(DataTable dtInput)
        {
            // remove spaces, dashes, periods, add zeroes on left when length is less than 9
            DataTable dtOut = dtInput.Copy();
            // 2015-06-23
            if ((this.InputFormat.Trim().Equals("WB-WARN23")) || (InputFormat.Trim().Equals("Warner Brothers (Angel City)")) || (InputFormat.Trim().Equals("Warner Brothers (On-Air)")) || (InputFormat.Trim().Equals("WB-WARN23-AC")) || (InputFormat.Trim().Equals("WB-WARN23-OA")))
            {
                // do nothing
            }
            else if (dtOut.Columns.Contains("SSN"))
            {
                for (int i = 0; i < dtOut.Rows.Count; i++)
                {
                    String strSSNIn = dtOut.Rows[i]["SSN"].ToString().Trim();
                    this.ValidateSSN(ref strSSNIn);
                    String strSSNOut = strSSNIn;
                        if ((this.InputFormat.Trim().Equals("WB-WARN23")) || (InputFormat.Trim().Equals("Warner Brothers (Angel City)")) || (InputFormat.Trim().Equals("Warner Brothers (On-Air)")) || (InputFormat.Trim().Equals("WB-WARN23-AC")) || (InputFormat.Trim().Equals("WB-WARN23-OA")))
                        {
                            dtOut.Rows[i]["SSN"] = strSSNOut;
                            if (dtOut.Rows[i]["SSN"].Equals("000000000"))
                            {
                                dtOut.Rows[i]["SSN"] = "";
                            }
                        }
                        else 
                        {
                            // dtOut.Rows[i]["SSN"] = strSSNOut.PadLeft(9, '0');
                            if (dtOut.Rows[i]["SSN"].Equals("000000000"))
                            {
                                dtOut.Rows[i]["SSN"] = "";
                            }
                            else dtOut.Rows[i]["SSN"] = strSSNOut;
                        }
                }
            }
            dtOut.AcceptChanges();
            return (dtOut);
        }

        public String GetCountryCode(String strState)
        {
           String strCountryCode = String.Empty;
           

           return (strCountryCode);
        }

        public DataTable FixWorkZipCodes(DataTable dtInput)
        {
            // remove spaces, dashes, periods, add zeroes on left when length is less than 9
            DataTable dtOut = dtInput.Copy();
            if (dtOut.Columns.Contains("work_zip") && dtOut.Columns.Contains("work_country"))
            {
                for (int i = 0; i < dtOut.Rows.Count; i++)
                {
                    String WorkZipIn = dtOut.Rows[i]["work_zip"].ToString().Trim();
                    String WorkState = dtOut.Rows[i]["work_state"].ToString().Trim();
                    String WorkCountry = dtOut.Rows[i]["work_country"].ToString().Trim();
                }
            }
            dtOut.AcceptChanges();
            return (dtOut);
        }


        public DataTable FixTimecardHourlyRates(DataTable dtInput)
        {
            // remove spaces, dashes, periods, add zeroes on left when length is less than 9
            DataTable dtOut = dtInput.Copy();
            if (dtOut.Columns.Contains("hourly_rate"))
            {
                for (int i = 0; i < dtOut.Rows.Count; i++)
                {
                    String strHourlyRateIn = dtOut.Rows[i]["hourly_rate"].ToString().Trim();
                    if ((strHourlyRateIn.Contains("$")) || (strHourlyRateIn.Contains(",")) || (strHourlyRateIn.Contains(" ")))
                    {
                        String strHourlyRateOut = strHourlyRateIn.Replace("$", "").Replace(" ", "").Replace(",", "");
                        //                    if (strSSNOut.Length < 9)
                        //                    {
                        dtOut.Rows[i]["hourly_rate"] = strHourlyRateOut;
                    }
                    //                    }
                    if (dtOut.Columns.Contains("premium_pay"))
                    {
                        strHourlyRateIn = dtOut.Rows[i]["premium_pay"].ToString().Trim();
                        if ((strHourlyRateIn.Contains("$")) || (strHourlyRateIn.Contains(",")) || (strHourlyRateIn.Contains(" ")))
                        {
                            String strHourlyRateOut = strHourlyRateIn.Replace("$", "").Replace(" ", "").Replace(",", "");
                            //                    if (strSSNOut.Length < 9)
                            //                    {
                            dtOut.Rows[i]["premium_pay"] = strHourlyRateOut;
                        }
                        else if (strHourlyRateIn.Equals("$-"))
                        {
                            dtOut.Rows[i]["premium_pay"] = "";
                        }

                    }
                    if (dtOut.Columns.Contains("work_units"))
                    {
                        String strWorkUnits = dtOut.Rows[i]["work_units"].ToString().Trim();
                        if (String.IsNullOrEmpty(strWorkUnits))
                        {
                            dtOut.Rows[i]["work_units"] = 0;
                        }
                    }
                }
            }
            dtOut.AcceptChanges();
            return (dtOut);
        }

        public DataTable FixTimecardHourlyScaleRates(DataTable dtInput)
        {
            // remove spaces, dashes, periods, add zeroes on left when length is less than 9
            DataTable dtOut = dtInput.Copy();
            if (dtOut.Columns.Contains("hourly_rate") && dtOut.Columns.Contains("idProject") && dtOut.Columns.Contains("occ_code"))
            {
                for (int i = 0; i < dtOut.Rows.Count; i++)
                {
                    String strSSN = dtOut.Rows[i]["SSN"].ToString().Trim();
                    String strHourlyRate = dtOut.Rows[i]["hourly_rate"].ToString().Trim();
                    String strProjectId = dtOut.Rows[i]["idProject"].ToString().Trim();
                    int idProject = Convert.ToInt32(dtOut.Rows[i]["idProject"].ToString().Trim());
                    String strOccCode = dtOut.Rows[i]["occ_code"].ToString().Trim();
                    DataTable dtScaleRates = GetEmployeeScaleRates(idProject, strSSN, strOccCode);
                    if (dtScaleRates != null)
                    {
                        if (dtScaleRates.Rows.Count > 0)
                        {
                            dtOut.Rows[i]["hourly_rate"] = dtScaleRates.Rows[0]["pay_rate"];
                        }
                    }
                }
            }
            dtOut.AcceptChanges();
            return (dtOut);
        }


        public DataTable GetBarryFialkContractTypes()
        {
            String strSQL = "SELECT * from vwIF_BarryFialkContractTypes ";
            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strSQL = "SELECT * from CapsPay.vwIF_BarryFialkContractTypes ";
            }
            DataTable dtOutput = new DataTable();
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            cmdRead.CommandText = strSQL;
            cmdRead.CommandType = CommandType.Text;
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            // System.Console.WriteLine("connection string={0}\n", ReadConnection.ConnectionString);
            // System.Console.WriteLine("command={0}\n", cmdRead.CommandText);
            if (reader.HasRows)
            {
                System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
            }
            dtOutput.Load(reader);
            ReadConnection.Close();
            cmdRead.Dispose();
            ReadConnection.Dispose();
            return (dtOutput);

        }

        public DataTable GetProjectLocation(DataTable dtInput, String strProjectState)
        {
            DataTable dtOutput = dtInput.Copy();
            for (int i = 0; i < dtOutput.Rows.Count; i++)
            {
                if (!dtOutput.Rows[i]["state"].ToString().Equals(strProjectState))
                {
                    dtOutput.Rows[i].Delete();
                }
            }
            dtOutput.AcceptChanges();
            return dtOutput;
        }

        public DataTable GetProjectLocation(int idProject, string strSearchToken)
        {
            DataTable dtOutput = new DataTable();
            String strFirstFilter = " idProject= @idProject  " +
                    " AND (cl_project_location.zip = '@strSearchToken' OR cl_project_location.state = '@strSearchToken' OR cl_project_location.country = '@strSearchToken') ";

            if (this.SchemaFormat.Equals("Column_Name_Id"))
            {
                strFirstFilter = " Project_Id = @idProject  " +
                    " AND (cl_project_location.zip = '@strSearchToken' OR cl_project_location.state = '@strSearchToken' OR cl_project_location.country = '@strSearchToken') ";
            }
            strFirstFilter = strFirstFilter.Replace("@strSearchToken", strSearchToken);

            if (m_ProjectList != null)
            {
                if (m_ProjectList.Rows.Count > 0)
                {
                    strFirstFilter = strFirstFilter.Replace("@idProject", idProject.ToString().Trim());
                    strFirstFilter = strFirstFilter.Replace("cl_project_location.", "");
                    DataRow[] drFound = m_ProjectList.Select(strFirstFilter);
                    dtOutput = m_ProjectList.Clone();
                    for (int i = 0; i < drFound.Length; i++)
                    {
                        dtOutput.ImportRow(drFound[i]);
                    }
                }
            }
            else
            {
                String strSQL = "SELECT cl_project_location.idProject, cl_project_location.state, cl_project_location.zip, cl_project_location.country " +
                        " FROM cl_project_location  " +
                        " LEFT JOIN su_location ON su_location.idLocation = cl_project_location.idLocation " +
                        " WHERE " + strFirstFilter +
                        " AND loc_local_tax_code = '' " +
                        " AND loc_code NOT LIKE '%-%'  " +
                        " AND cl_project_location.Deleted = 0  " +
                        " AND su_location.Deleted = 0 " +
                        " ORDER BY cl_project_location.state  ";

                if (this.SchemaFormat.Equals("Column_Name_Id"))
                {
                    strSQL = "SELECT cl_project_location.Project_Id, cl_project_location.state, cl_project_location.zip, cl_project_location.country " +
                                            " FROM CapsPay.cl_project_location  " +
                                            " LEFT JOIN CapsPay.su_location ON su_location.Location_Id = cl_project_location.Location_Id " +
                                            " WHERE " + strFirstFilter +
                                            " AND loc_local_tax_code = '' " +
                                            " AND loc_code NOT LIKE '%-%'  " +
                                            " AND cl_project_location.Is_Deleted = 0  " +
                                            " AND su_location.Is_Deleted = 0 " +
                                            " ORDER BY cl_project_location.state  ";

                }
                int nCapsPayUserId = GetCapsPayUserId();
                CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
                System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
                if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
                {
                    ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
                }
                else
                {
                    ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
                }

                ReadConnection.Open();
               System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
                cmdRead.Connection = ReadConnection;
                cmdRead.CommandText = strSQL;
                cmdRead.CommandType = CommandType.Text;
                System.Data.SqlClient.SqlParameter pidProject = new System.Data.SqlClient.SqlParameter("@idProject", System.Data.SqlDbType.BigInt);
                pidProject.Value = idProject;
                cmdRead.Parameters.Add(pidProject);
                //cmdRead.Parameters.Add("@filter", System.Data.SqlDbType.VarChar).Value = strNameFilter;
                cmdRead.Prepare();
                System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
                // System.Console.WriteLine("connection string={0}\n", ReadConnection.ConnectionString);
                // System.Console.WriteLine("command={0}\n", cmdRead.CommandText);
                if (reader.HasRows)
                {
                    System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
                }
                dtOutput.Load(reader);
                ReadConnection.Close();
                cmdRead.Dispose();
                ReadConnection.Dispose();
            }
            return (dtOutput);
        }


        public DataTable GetProjectLocations(int idProject)
        {
            String strSQL = "SELECT cl_project_location.idProject, cl_project_location.state, cl_project_location.zip, cl_project_location.country " +
                    " FROM cl_project_location  " +
                    " LEFT JOIN su_location ON su_location.idLocation = cl_project_location.idLocation " +
                    " WHERE idProject= @idProject  " +
                    " AND loc_local_tax_code = '' " +
                    " AND loc_code NOT LIKE '%-%'  " +
                    " AND cl_project_location.Deleted = 0  " +
                    " AND su_location.Deleted = 0 " +
                    " ORDER BY cl_project_location.state  ";

            if (SchemaFormat.Equals("COLUMN_NAME_ID"))
            {
               strSQL = "SELECT cl_project_location.Project_Id, cl_project_location.state, cl_project_location.zip, cl_project_location.country " +
                        " FROM CapsPay.cl_project_location  " +
                        " LEFT JOIN CapsPay.su_location ON su_location.Location_Id = cl_project_location.Location_Id " +
                        " WHERE Project_Id= @idProject  " +
                        " AND loc_local_tax_code = '' " +
                        " AND loc_code NOT LIKE '%-%'  " +
                        " AND cl_project_location.Is_Deleted = 0  " +
                        " AND su_location.Is_Deleted = 0 " +
                        " ORDER BY cl_project_location.state  ";

            }

            DataTable dtOutput = new DataTable();
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null ) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            cmdRead.CommandText = strSQL;
            cmdRead.CommandType = CommandType.Text;
            System.Data.SqlClient.SqlParameter pidProject = new System.Data.SqlClient.SqlParameter("@idProject", System.Data.SqlDbType.BigInt);
            pidProject.Value = idProject;
            cmdRead.Parameters.Add(pidProject);
            //cmdRead.Parameters.Add("@filter", System.Data.SqlDbType.VarChar).Value = strNameFilter;
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            // System.Console.WriteLine("connection string={0}\n", ReadConnection.ConnectionString);
            // System.Console.WriteLine("command={0}\n", cmdRead.CommandText);
            if (reader.HasRows)
            {
                System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
            }
            dtOutput.Load(reader);
            ReadConnection.Close();
            cmdRead.Dispose();
            ReadConnection.Dispose();
            return (dtOutput);

        }

        public DataTable GetProjectLocationsAll(int idProject)
        {
            String strSQL = " SELECT cl_project_location.idProject, cl_project.Proj_Name,  cl_project_location.address_1 , cl_project_location.city, cl_project_location.state, su_location.loc_local_tax_code, " + 
                     " cl_project_location.zip, cl_project_location.country, " +
                     " su_location.loc_name, su_location.loc_code, cl_project_location.idLocation " +
                     " FROM cl_project_location   " +
                     " LEFT JOIN su_location ON su_location.idLocation = cl_project_location.idLocation  " +
                     " LEFT JOIN cl_project ON cl_project_location.idProject = cl_project.idProject " + 
                     " WHERE cl_project.idProject= @idProject " +
                     " AND cl_project_location.Deleted = 0   " +
                     " AND su_location.Deleted = 0  " +
                     " ORDER BY cl_project_location.state, cl_project_location.zip ";


            if (SchemaFormat.Equals("Column_Name_Id"))
            {
            strSQL = " SELECT cl_project_location.Project_Id, cl_project.Proj_Name,  cl_project_location.Addr_Line_1 , cl_project_location.city, cl_project_location.state, su_location.loc_local_tax_code, " +
                     " cl_project_location.zip, cl_project_location.country, " +
                     " su_location.loc_name, su_location.loc_code, cl_project_location.Location_id " +
                     " FROM CapsPay.cl_project_location   " +
                     " LEFT JOIN CapsPay.su_location ON su_location.Location_Id = cl_project_location.Location_id  " +
                     " LEFT JOIN CapsPay.cl_project ON cl_project_location.Project_Id = cl_project.Project_id " +
                     " WHERE cl_project.Project_Id= @idProject " +
                     " AND cl_project_location.Is_Deleted = 0   " +
                     " AND su_location.Is_Deleted = 0  " +
                     " ORDER BY cl_project_location.state, cl_project_location.zip ";
            }

            DataTable dtOutput = new DataTable();
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.ReadServer == null) || (this.ReadServer.Trim().Length == 0))
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            cmdRead.CommandText = strSQL;
            cmdRead.CommandType = CommandType.Text;
            System.Data.SqlClient.SqlParameter pidProject = new System.Data.SqlClient.SqlParameter("@idProject", System.Data.SqlDbType.BigInt);
            pidProject.Value = idProject;
            cmdRead.Parameters.Add(pidProject);
            //cmdRead.Parameters.Add("@filter", System.Data.SqlDbType.VarChar).Value = strNameFilter;
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            // System.Console.WriteLine("connection string={0}\n", ReadConnection.ConnectionString);
            // System.Console.WriteLine("command={0}\n", cmdRead.CommandText);
            if (reader.HasRows)
            {
                System.Console.WriteLine("record count={0}\n", reader.RecordsAffected);
            }
            dtOutput.Load(reader);
            ReadConnection.Close();
            cmdRead.Dispose();
            ReadConnection.Dispose();
            return (dtOutput);

        }

        public DataTable RemoveEmployeesFromTimecards(DataTable dtInput, int nMininumSSNLength, int nMaximumSSNLength)
        {
            DataTable dtOut = dtInput.Copy();
            if (dtOut.Columns.Contains("SSN"))
            {
                for (int i = 0; i < dtOut.Rows.Count; i++)
                {
                    int nSSNLength = dtOut.Rows[i]["SSN"].ToString().Trim().Length;
                    if ((nSSNLength < nMininumSSNLength) || (nSSNLength > nMaximumSSNLength) || dtOut.Rows[i]["SSN"].ToString().Trim().Equals("000000SSN") || dtOut.Rows[i]["SSN"].ToString().Trim().Equals("000000000"))
                    {
                        dtOut.Rows[i].Delete();
                    }
                }
            }
            dtOut.AcceptChanges();
            return (dtOut);
        }

        public DataTable RemoveZeroEarningsFromTimecards(DataTable dtInput, DataTable dtColumnMappings)
        {
            Decimal nEarningsAmount = 0M;
            DataTable dtOut = dtInput.Copy();
            for (int j = 0; j < dtInput.Rows.Count; j++)
            {
                nEarningsAmount = 0M;
                for (int i = 0; i < dtColumnMappings.Rows.Count; i++)
                {
                    String strEarningsColumn = dtColumnMappings.Rows[i]["is_earnings_column"].ToString();
                    if (strEarningsColumn.Equals("1"))
                    {
                        String strFieldName = dtColumnMappings.Rows[i]["column_name_out"].ToString().Trim();
                        if (dtInput.Columns.Contains(strFieldName))
                        {
                            try
                            {
                                String strAmount = dtInput.Rows[j][strFieldName].ToString().Trim();
                                if (strAmount.Length > 0)
                                {
                                    nEarningsAmount += Convert.ToDecimal(strAmount);
                                }
                            }
                            catch (Exception ex9)
                            {
                                System.Console.WriteLine(ex9.Message);
                                System.Console.WriteLine(ex9.StackTrace);
                            }
                        }
                    }
                }
                if (nEarningsAmount == 0)
                {
                    dtOut.Rows[j].Delete();
                }
            }
            dtOut.AcceptChanges();
            return (dtOut);
        }


        public DataTable RenameColumnHeaders(DataTable dtInput, DataTable dtColumnMappings)
        {
            DataTable dtOutput = new DataTable();
            dtOutput = dtInput.Copy();
            String[] oldColumnNames = {"CdeptNo", "ContType", "CostCode", "CpayPeriod", "CperfType", "CpayType", "CunionNo", "CwccCode", "DedCode", "Dept", "DeptNo", "Div", "DworkEnd", "DworkStart", "EarnCode", "EndTime", "Engagement", "Job", "Nrate", "Nscale", "Nunits", "Project", "Ssn", "StartTime", "Employee Id", "Employee ID"};
            String[] newColumnNames = { "cdeptno", "cconttype", "costcode", "cpayperiod", "Project_Name", "cpaytype", "cunionno", "cwccode", "cdedcode", "dept", "deptno", "div", "dworkend", "dworkstart", "work_description", "endtime", "cengageid", "job", "nrate", "nscale", "nunits", "project_gl", "SSN", "starttime", "employee_id", "employee_id"};
            for (int i = 0; i < dtColumnMappings.Rows.Count; i++ )
            {
                String oColumn = dtColumnMappings.Rows[i]["column_name_in"].ToString().Trim();
                String newColumnName = dtColumnMappings.Rows[i]["column_name_out"].ToString().Trim();
                if (dtOutput.Columns.Contains(oColumn))
                {
                    int iPosition = dtOutput.Columns[oColumn].Ordinal;
                    if (oColumn.Equals("DATE", StringComparison.CurrentCultureIgnoreCase) && !dtOutput.Columns.GetType().Equals(System.Type.GetType("System.DateTime")))
                    {
                        dtOutput.Columns.Add("work_start_date", Type.GetType("System.DateTime"));
                    }
                    else 
                        dtOutput.Columns[iPosition].ColumnName = newColumnName;
                }
            }
            System.Console.WriteLine("RenameColumnHeaders()\n");
            for (int j = 0; j < dtOutput.Columns.Count; j++)
            {
                System.Console.WriteLine("{0}. {1}\n", j, dtOutput.Columns[j].ToString());
            }
            return (dtOutput);
        }



        public DataTable RenameBluePrintColumnHeaders(DataTable dtInput, DataTable dtColumnMappings)
        {
            DataTable dtOutput = new DataTable();
            dtOutput = dtInput.Copy();
            String[] oldColumnNames = { "CdeptNo", "ContType", "CostCode", "CpayPeriod", "CperfType", "CpayType", "CunionNo", "CwccCode", "DedCode", "Dept", "DeptNo", "Div", "DworkEnd", "DworkStart", "EarnCode", "EndTime", "Engagement", "Job", "Nrate", "Nscale", "Nunits", "Project", "Ssn", "StartTime", "Employee Id", "Employee ID" };
            String[] newColumnNames = { "cdeptno", "cconttype", "costcode", "cpayperiod", "Project_Name", "cpaytype", "cunionno", "cwccode", "cdedcode", "dept", "deptno", "div", "dworkend", "dworkstart", "work_description", "endtime", "cengageid", "job", "nrate", "nscale", "nunits", "project_gl", "SSN", "starttime", "employee_id", "employee_id" };
            for (int i = 0; i < dtColumnMappings.Rows.Count; i++)
            {
                String oColumn = dtColumnMappings.Rows[i]["column_name_in"].ToString().Trim();
                String newColumnName = dtColumnMappings.Rows[i]["column_name_out"].ToString().Trim();
                if (dtOutput.Columns.Contains(oColumn))
                {
                    int iPosition = dtOutput.Columns[oColumn].Ordinal;
                    dtOutput.Columns[iPosition].ColumnName = newColumnName;
                }
            }
            System.Console.WriteLine("RenameColumnHeaders()\n");
            for (int j = 0; j < dtOutput.Columns.Count; j++)
            {
                System.Console.WriteLine("{0}. {1}\n", j, dtOutput.Columns[j].ToString());
            }
            return (dtOutput);
        }

        public DataTable RenameWBColumnHeaders(DataTable dtInput)
        {
            DataTable dtOutput = new DataTable();
            dtOutput = dtInput.Copy();
            String[] oldColumnNames = { "CdeptNo", "ContType", "CostCode", "CpayPeriod", "CperfType", "CpayType", "CunionNo", "CwccCode", "DedCode", "Dept", "DeptNo", "Div", "DworkEnd", "DworkStart", "EarnCode", "EndTime", "Engagement", "Job", "Nrate", "Nscale", "Nunits", "Project", "Ssn", "StartTime", "Employee Id", "Employee ID"};
            String[] newColumnNames = { "cdeptno", "cconttype", "costcode", "cpayperiod", "Project_Name", "cpaytype", "cunionno", "cwccode", "cdedcode", "dept", "deptno", "div", "dworkend", "dworkstart", "work_description", "endtime", "cengageid", "job", "nrate", "nscale", "nunits", "project_gl", "SSN", "starttime", "employee_id", "employee_id" };
            foreach (String oColumn in oldColumnNames)
            {
                if (dtOutput.Columns.Contains(oColumn))
                {
                    int iPosition = dtOutput.Columns[oColumn].Ordinal;
                    dtOutput.Columns[iPosition].ColumnName = newColumnNames[iPosition];
                }
            }
            return (dtOutput);
        }

        public int CapsPayInvokeImporter()
        {
            string strURL = CapsPayImportInvokeURL.Trim().Replace("{idInterface_batch}", BatchId.ToString().Trim());
            
            q_BatchesProcessed.Enqueue(BatchId.ToString().Trim());



            // 1. run vi_interface_transfer_deduction to move deductions out of timecard table
            // 2. invoke the URL of the web server
            // 3. run vi_interface_transfer_deduction_to_tc_timecard_deduction to create the deductions after the timecards have been created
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
                }
            */
            


                int nCapsPayUserId = GetCapsPayUserId();
                CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
                System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
                if (this.WriteServer.Trim().Length == 0)
                {
                    WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
                }
                else
                {
                    WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
                }

                WriteConnection.Open();

                if (WriteConnection.State == ConnectionState.Open)
                {
                       System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                        cmd.Connection = WriteConnection;
                        cmd.CommandType = CommandType.StoredProcedure;
                        if (SchemaFormat.Equals("Column_Name_Id"))
                            cmd.CommandText = "CapsPay.vi_interface_transfer_deduction";
                        else
                            cmd.CommandText = "vi_interface_transfer_deduction";
                        cmd.Parameters.Add("@pidInterface_batch", System.Data.SqlDbType.BigInt);
                        cmd.Parameters["@pidInterface_batch"].Value = this.BatchId;
                        cmd.Prepare();
                        cmd.ExecuteNonQuery();
                        cmd.Dispose();
                }
                // WriteConnection.Close();
                // WriteConnection.Dispose();
                System.Console.WriteLine("{0}\n", strURL);
                try
                {
                    // Create a request using a URL that can receive a post. 

                    if (SchemaFormat.Equals("idColumnName"))
                    {
                        System.Net.WebRequest request = System.Net.HttpWebRequest.Create(strURL);
                        System.Net.WebResponse response = request.GetResponse();
                        StreamReader reader = new StreamReader(response.GetResponseStream());
                        Status = reader.ReadToEnd();
                        response.Close();
                    }
                    else
                    {
                        System.Net.WebRequest request = System.Net.WebRequest.Create(strURL);
                        request.Method = "POST";
                        string postData = BatchId.ToString().Trim();
                        byte[] byteArray = Encoding.UTF8.GetBytes(postData);
                        request.ContentType = "application/json";
                        request.ContentLength = byteArray.Length;
                        Stream dataStream = request.GetRequestStream();
                        dataStream.Write(byteArray, 0, byteArray.Length);
                        dataStream.Close();
                        System.Net.WebResponse response = request.GetResponse();
                        Console.WriteLine(((System.Net.HttpWebResponse)response).StatusDescription);
                        dataStream = response.GetResponseStream();
                        StreamReader reader = new StreamReader(dataStream);
                        string responseFromServer = reader.ReadToEnd();
                        this.Status = responseFromServer;
                        Console.WriteLine(responseFromServer);
                        reader.Close();
                        dataStream.Close();
                        response.Close();
                    }
                    
                }
                catch (Exception ex99)
                {
                    System.Console.WriteLine(ex99.Message);
                    System.Console.WriteLine(ex99.Source);
                    System.Console.WriteLine(ex99.StackTrace);
                }

            
                // WriteConnection.Open();
                if (WriteConnection.State == ConnectionState.Open)
                {
                       System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                        cmd.Connection = WriteConnection;
                        cmd.CommandType = CommandType.StoredProcedure;
                        if (SchemaFormat.Equals("Column_Name_Id"))
                            cmd.CommandText = "CapsPay.vi_interface_transfer_deduction_to_tc_timecard_deduction";
                        else 
                            cmd.CommandText = "vi_interface_transfer_deduction_to_tc_timecard_deduction";
                        cmd.Parameters.Add("@pidInterface_batch", System.Data.SqlDbType.BigInt);
                        cmd.Parameters["@pidInterface_batch"].Value = this.BatchId;
                        cmd.Prepare();
                        cmd.ExecuteNonQuery();
                        cmd.Dispose();
                }
                if (WriteConnection.State == ConnectionState.Open)
                {
                       System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                        cmd.Connection = WriteConnection;
                        cmd.CommandType = CommandType.StoredProcedure;
                        if (SchemaFormat.Equals("Column_Name_Id"))
                            cmd.CommandText = "CapsPay.vi_interface_fix_zip_codes";
                        else
                            cmd.CommandText = "vi_interface_fix_zip_codes";
                        cmd.Parameters.Add("@idInterface_batch", System.Data.SqlDbType.BigInt);
                        cmd.Parameters["@idInterface_batch"].Value = this.BatchId;
                        cmd.Prepare();
                        cmd.ExecuteNonQuery();
                        cmd.Dispose();
                }

                if (m_InputFormat.Equals("Employee", StringComparison.InvariantCultureIgnoreCase))
                {
                    if (WriteConnection.State == ConnectionState.Open)
                    {
                        try
                        {
                            System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                            cmd.Connection = WriteConnection;
                            cmd.CommandType = CommandType.Text;
                            if (SchemaFormat.Equals("Column_Name_Id"))
                                // cmd.CommandText = appSettings.AddNewEEAddresses;
                                System.Console.WriteLine("fixme");
                            else
                            {
                                cmd.CommandText = appSettings.AddNewEEAddresses;
                                cmd.Parameters.Add("@idInterface_batch", System.Data.SqlDbType.BigInt);
                                cmd.Parameters["@idInterface_batch"].Value = this.BatchId;
                                cmd.ExecuteNonQuery();
                            }
                            cmd.Dispose();
                        }
                        catch (Exception exEEAddress)
                        {
                            System.Console.WriteLine("Exception creating new EE addresses\n");
                            System.Console.WriteLine(exEEAddress.Message);
                        }
                    }


                    if (WriteConnection.State == ConnectionState.Open)
                    {
                        try
                        {
                            System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                            cmd.Connection = WriteConnection;
                            cmd.CommandType = CommandType.Text;
                            if (SchemaFormat.Equals("Column_Name_Id"))
                                System.Console.WriteLine("fixme");
                            else
                            {
                                cmd.CommandText = appSettings.UpdateEEPhoneNumber;
                                cmd.Parameters.Add("@idInterface_batch", System.Data.SqlDbType.BigInt);
                                cmd.Parameters["@idInterface_batch"].Value = this.BatchId;
                                cmd.ExecuteNonQuery();
                            }
                            cmd.Dispose();
                        }
                        catch (Exception exEEAddress)
                        {
                            System.Console.WriteLine("Exception updating EE phone numbers\n");
                            System.Console.WriteLine(exEEAddress.Message);
                        }
                    }


                    if (WriteConnection.State == ConnectionState.Open)
                    {
                        try
                        {
                            System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                            cmd.Connection = WriteConnection;
                            cmd.CommandType = CommandType.Text;
                            if (SchemaFormat.Equals("Column_Name_Id"))
                                cmd.CommandText = appSettings.UpdateEEPayPeriod;
                            else
                            {
                                cmd.CommandText = appSettings.UpdateEEPayPeriod;
                                cmd.Parameters.Add("@idInterface_batch", System.Data.SqlDbType.BigInt);
                                cmd.Parameters["@idInterface_batch"].Value = this.BatchId;
                                cmd.ExecuteNonQuery();
                            }
                            cmd.Dispose();
                        }
                        catch (Exception exEEAddress)
                        {
                            System.Console.WriteLine("Exception updating EE pay frequencies\n");
                            System.Console.WriteLine(exEEAddress.Message);
                        }
                    }
                }

                if (WriteConnection.State == ConnectionState.Open)
                {
                    try
                    {
                        System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                        cmd.Connection = WriteConnection;
                        cmd.CommandType = CommandType.Text;
                        if (SchemaFormat.Equals("Column_Name_Id"))
                            cmd.CommandText = appSettings.UpdatePCPayCardGrossActualWorkHours;
                        else
                            cmd.CommandText = appSettings.UpdatePCPayCardGrossActualWorkHours;
                        cmd.Parameters.Add("@idInterface_batch", System.Data.SqlDbType.BigInt);
                        cmd.Parameters["@idInterface_batch"].Value = this.BatchId;
                        // cmd.Prepare();
                        cmd.ExecuteNonQuery();
                        cmd.Dispose();
                    }
                    catch (Exception exEEAddress)
                    {
                        System.Console.WriteLine("Exception updating PC pay card gross actual work hours\n");
                        System.Console.WriteLine(exEEAddress.Message);
                    }
                }
                WriteConnection.Close();
                WriteConnection.Dispose();

            return 1;
        }


        public int SaveClientProductionJobNumber(int idClient, String prod_job_num , String description)
        {
            if (String.IsNullOrEmpty(description)) return -1;


            Int32 nID = 0;
            DataTable dtCPJ = new DataTable();
            /*
             * 1. insert row in cc_cost_code
             * 2. get id() of new row from cc_cost_code
             * 3. get cl_client.idcost_group
             * 3. insert row in cc_cost_group_detail (foreign keys: cc_cat_type.cat_type, cc_overhead_type.overhead_type)
             */

            String strSelect = "SELECT * FROM cl_client_prod_job_num   " +
                  " WHERE idclient = @idClient AND description = '@cpj_description' AND Deleted = 0 ";
            if (SchemaFormat.Equals("Column_Name_Id"))
            {
                    strSelect = "SELECT * FROM capspay.cl_client_prod_job_num   " +
                            " WHERE client_id = @idClient AND description = '@cpj_description' AND Is_Deleted = 0 ";
            }

            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if (this.ReadServer.Trim().Length == 0)
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            // System.Console.ReadLine("connection open\n");
           System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
            cmd.Connection = ReadConnection;

            ReadConnection.Open();
            if (ReadConnection.State == ConnectionState.Open)
            {
                String strQuery = strSelect.Replace("@idClient", idClient.ToString()).Replace("@cpj_description", description);
                cmd.CommandText = strQuery;
                cmd.CommandType = CommandType.Text;
                cmd.CommandTimeout = 900;
                // cmd.CommandType = CommandType.StoredProcedure;
                cmd.Prepare();
                System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                if (reader.HasRows)
                {
                    dtCPJ.Load(reader);
                    if (SchemaFormat.Equals("Column_Name_Id"))
                        nID = Convert.ToInt32(dtCPJ.Rows[0]["client_prod_job_num_id"].ToString());
                    else
                        nID = Convert.ToInt32(dtCPJ.Rows[0]["idclient_prod_job_num"].ToString());
                }
                reader.Close();
            }
            ReadConnection.Close();
            int nRecordsAdded = 0;

            if (nID == 0)
            {
                int nCapsPayUserId = GetCapsPayUserId();
                //            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
                System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
                if ((this.WriteServer == null) || (this.WriteServer.Trim().Length == 0))
                {
                    WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
                }
                else
                {
                    WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
                }
                WriteConnection.Open();
                if (WriteConnection.State == ConnectionState.Open)
                {
                    // string strDescription = "";
                    // System.Console.WriteLine("connection open\n");
                    cmd = new System.Data.SqlClient.SqlCommand();
                    cmd.Connection = WriteConnection;
                    cmd.CommandType = CommandType.Text;
                    // cmd.CommandText = "INSERT INTO vi_interface_batch (file_name, description, id_client, Client_Name, id_project, Proj_Name, create_datetime, update_datetime, update_user) VALUES (@file_name, @description, @idClient, @Client_Name, @idProject, @Proj_Name, @create_datetime, @update_datetime, @update_user)";
                    if (String.IsNullOrEmpty(prod_job_num))
                    {
                        // need to change
                        // cmd.CommandText = "SELECT COUNT(*) AS prod_job_count FROM cl_client_prod_job_num WHERE idClient = @idClient";
                        // cmd.CommandText = "SELECT MAX(CAST(prod_job_num AS UNSIGNED)) AS prod_job_count FROM cl_client_prod_job_num WHERE idClient = @idClient";
                        /*                    cmd.Parameters.Add("@idClient", System.Data.SqlDbType.Int).Value = idClient;
                                            cmd.Prepare();
                                            System.Data.SqlClient.SqlDataReader reader1 = cmd.ExecuteReader();
                                            if (reader1.HasRows)
                                            {
                                                while (reader1.Read())
                                                {
                                                    int prod_job_count = Convert.ToInt32(reader1["prod_job_count"].ToString());
                                                    prod_job_num = (prod_job_count + 1).ToString().Trim();
                                                }
                                            }
                                            else
                                                prod_job_num = "1";
                                            reader1.Close();
                                            reader1.Dispose();
                        */
                        prod_job_num = GetNextClientProductionJobNumber(idClient);

                    }

                    cmd.CommandText = "INSERT INTO cl_client_prod_job_num (   " +
                        " idclient, prod_job_num " +
                        " ,description  ,Deleted   ,update_count  , " +
                        " create_datetime  ,update_datetime  ,update_user " +
                        " ) VALUES ( " +
                        " @idclient, @prod_job_num " +
                        " ,@description  , @Deleted   , @update_count  , " +
                        " @create_datetime  , @update_datetime  , @update_user ); SELECT idClientProdJobNum = SCOPE_IDENTITY();";
                    if (this.SchemaFormat.Equals("Column_Name_Id"))
                    {
                        cmd.CommandText = "INSERT INTO CapsPay.cl_client_prod_job_num (   " +
                            " client_id, prod_job_num " +
                            " ,description  ,Is_Deleted   ,update_count  , " +
                            " created_on  ,updated_on  ,updated_by " +
                            " ) VALUES ( " +
                            " @idclient, @prod_job_num " +
                            " ,@description  , @Deleted   , @update_count  , " +
                            " @create_datetime  , @update_datetime  , @update_user ); SELECT idClientProdJobNum = SCOPE_IDENTITY();";
                    }

                    cmd.Parameters.Add("@prod_job_num", System.Data.SqlDbType.VarChar, 15).Value = prod_job_num;
                    cmd.Parameters.Add("@description", System.Data.SqlDbType.VarChar, 60).Value = description;
                    cmd.Parameters.Add("@idClient", System.Data.SqlDbType.Int).Value = idClient;
                    cmd.Parameters.Add("@Deleted", System.Data.SqlDbType.Int).Value = 0;
                    cmd.Parameters.Add("@update_count", System.Data.SqlDbType.Int).Value = 0;
                    cmd.Parameters.Add("@update_user", System.Data.SqlDbType.Int).Value = nCapsPayUserId;
                    cmd.Parameters.Add("@create_datetime", System.Data.SqlDbType.DateTime).Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                    cmd.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime).Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                    /*
                    System.Console.WriteLine(cmd.CommandText.ToString());
                    for (int k = 0; k < cmd.Parameters.Count; k++)
                    {
                        System.Console.WriteLine("{0}:{1}:{2}", k, cmd.Parameters[k].ParameterName.ToString(), cmd.Parameters[k].Value.ToString());
                    }
                     */
                    cmd.Prepare();
                    // cmd.ExecuteNonQuery();
                    try
                    {
                        nRecordsAdded = Convert.ToInt32(cmd.ExecuteScalar());
                    }
                    catch (Exception ex9)
                    {
                        nRecordsAdded = -1;
                        System.Console.WriteLine(ex9.Message);
                        System.Console.WriteLine(ex9.StackTrace);
                    }   
                        /*
                    cmd.CommandText = "SELECT LAST_INSERT_ID()";
                    System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                    if (reader.HasRows)
                    {
                        reader.Read();
                        nRecordsAdded = Convert.(reader[0].ToString());
                    }
                    reader.Close();
                    reader.Dispose();
                     * */
                    cmd.Dispose();
                }
                WriteConnection.Close();
                WriteConnection.Dispose();
            }
            return (nRecordsAdded);
        }

        public int SaveClientProductionJobNumbers(DataTable dtInput)
        {
            int nRecordsAdded = 0;
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
            if ((this.WriteServer == null) || (this.WriteServer.Trim().Length == 0))
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
            }
            else
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId.Trim()).Replace("{pwd}", this.WritePassword);
            }
            WriteConnection.Open();
            if (WriteConnection.State == ConnectionState.Open)
            {
                // string strDescription = "";
                // System.Console.WriteLine("connection open\n");
               System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand();
                cmd.Connection = WriteConnection;
                cmd.CommandType = CommandType.Text;
                // cmd.CommandText = "INSERT INTO vi_interface_batch (file_name, description, id_client, Client_Name, id_project, Proj_Name, create_datetime, update_datetime, update_user) VALUES (@file_name, @description, @idClient, @Client_Name, @idProject, @Proj_Name, @create_datetime, @update_datetime, @update_user)";


                cmd.CommandText= "INSERT INTO cl_client_prod_job_num(   " +
                    " idclient, prod_job_num " +
                    " ,description  ,Deleted   ,update_count  , " +
                    " create_datetime  ,update_datetime  ,update_user " +
                    " ) VALUES ( " +
                    " @idclient, @prod_job_num " +
                    " ,@description  , @Deleted   , @update_count  , " +
                    " @create_datetime  , @update_datetime  , @update_user ";

                if (this.SchemaFormat.Equals("Column_Name_Id"))
                {
                    cmd.CommandText = "INSERT INTO CapsPay.cl_client_prod_job_num (   " +
                        " client_id, prod_job_num " +
                        " ,description  , Is_Deleted   ,update_count  , " +
                        " created_on  ,updated_on  ,updated_by " +
                        " ) VALUES ( " +
                        " @idclient, @prod_job_num " +
                        " ,@description  , @Deleted   , @update_count  , " +
                        " @create_datetime  , @update_datetime  , @update_user ";
                }


                //cmd.Parameters.Add("@file_name", System.Data.SqlDbType.VarChar).Value = IsTimecardImport.Equals(true) ? TimecardImportFileName : EmployeeImportFileName;
                cmd.Parameters.Add("@prod_job_num", System.Data.SqlDbType.VarChar).Value = "";
                cmd.Parameters.Add("@description", System.Data.SqlDbType.VarChar).Value = "";
                cmd.Parameters.Add("@idClient", System.Data.SqlDbType.Int).Value = ClientId;
                cmd.Parameters.Add("@Deleted", System.Data.SqlDbType.Int).Value = 0;
                cmd.Parameters.Add("@update_user", System.Data.SqlDbType.Int).Value = nCapsPayUserId;
                cmd.Parameters.Add("@create_datetime", System.Data.SqlDbType.DateTime).Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                cmd.Parameters.Add("@update_datetime", System.Data.SqlDbType.DateTime).Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                cmd.Parameters.Add("@update_user", System.Data.SqlDbType.Int).Value = nCapsPayUserId;
                cmd.Prepare();
                for (int i = 0; i < dtInput.Rows.Count; i++)
                {
                    //cmd.Parameters["@file_name", System.Data.SqlDbType.VarChar).Value = IsTimecardImport.Equals(true) ? TimecardImportFileName : EmployeeImportFileName;
                    if ((dtInput.Columns.Contains("prod_job_num")) && (dtInput.Rows.Count > 0))
                        cmd.Parameters["@prod_job_num"].Value = dtInput.Rows[i]["prod_job_num"].ToString();
                    else
                        cmd.Parameters["@prod_job_num"].Value = "";

                    if ((dtInput.Columns.Contains("description")) && (dtInput.Rows.Count > 0))
                        cmd.Parameters["@description"].Value = dtInput.Rows[i]["description"].ToString();
                    else
                        cmd.Parameters["@description"].Value = "";

                    if ((dtInput.Columns.Contains("idClient")) && (dtInput.Rows.Count > 0))
                        cmd.Parameters["@idClient"].Value = dtInput.Rows[i]["idClient"].ToString();
                    else
                        cmd.Parameters["@idClient"].Value = 0;
                    cmd.Parameters["@Deleted"].Value = 0;
                    cmd.Parameters["@create_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                    cmd.Parameters["@update_datetime"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                    cmd.Parameters["@update_user"].Value = nCapsPayUserId;
                    cmd.Prepare();
                    cmd.ExecuteNonQuery();
                    cmd.CommandText = "SELECT LAST_INSERT_ID()";
                    System.Data.SqlClient.SqlDataReader reader = cmd.ExecuteReader();
                    if (reader.HasRows)
                    {
                        nRecordsAdded++;
                       reader.Read();
                      if (this.SchemaFormat.Equals("Column_Name_Id"))
                          dtInput.Rows[i]["client_prod_job_num_id"] = reader[0].ToString();
                      else
                          dtInput.Rows[i]["idclient_prod_job_num"] = reader[0].ToString();
                    }
                    reader.Close();
                    reader.Dispose();
                }
                dtInput.AcceptChanges();
                cmd.Dispose();
            }
            WriteConnection.Close();
            WriteConnection.Dispose();
            return (nRecordsAdded);
        }



        public DataTable SetParseAndReformatBarryFialkInputFile(DataTable dtTimecardsIn, DataTable dtContractList, DataTable dtProjectLocations, out DataTable dtCostCodes)
        {
            DataTable dtNew, dtOriginal = new DataTable();
            /* 
                                    // 2013-10-29
                                    CVenueInterface cvi = new CVenueInterface();
                                    cvi.WriteDatabase = this.cmbCPDatabaseList.Text;
                                    cvi.WriteServer = this.cmbCPServerList.Text;
                                    Interface.Properties.Settings appSettings = new Interface.Properties.Settings();
                                    cvi.WriteUserId = appSettings.WriteUserId;
                                    cvi.WritePassword = appSettings.WritePassword;

                                    // 2013-08-06: adding new columns to detail record
                                    dtIn.Columns.Add("scale_rate", Type.GetType("System.Int32"));
                                    dtIn.Columns.Add("nunits", Type.GetType("System.Decimal"));
                                    dtIn.Columns.Add("pay_period", Type.GetType("System.String"));
                                    dtIn.Columns.Add("idContract", Type.GetType("System.Int32"));
                                    dtIn.Columns.Add("idClient", Type.GetType("System.Int32"));
                                    dtIn.Columns.Add("Client_Name", Type.GetType("System.String"));
                                    dtIn.Columns.Add("idProject", Type.GetType("System.Int32"));
                                    dtIn.Columns.Add("contract_name", Type.GetType("System.String"));
                                    dtIn.Columns.Add("Proj_Name", Type.GetType("System.String"));
                                    // 2013-10-30: add union_id
                                    dtIn.Columns.Add("union_id", Type.GetType("System.String"));
                                    dtIn.Columns.Add("earnings_code", Type.GetType("System.String"));
                                    dtIn.Columns.Add("performance_type", Type.GetType("System.String"));
                                    dtIn.Columns.Add("worker_comp_type", Type.GetType("System.String"));
                                    dtIn.Columns.Add("Description", Type.GetType("System.String"));
                                    dtIn.Columns.Add("FileName", Type.GetType("System.String"));
                                    dtIn.Columns.Add("home_address_1", Type.GetType("System.String"));
                                    dtIn.Columns.Add("home_address_2", Type.GetType("System.String"));
                                    dtIn.Columns.Add("home_city", Type.GetType("System.String"));
                                    dtIn.Columns.Add("home_state", Type.GetType("System.String"));
                                    dtIn.Columns.Add("home_zip", Type.GetType("System.String"));
                                    dtIn.Columns.Add("home_country", Type.GetType("System.String"));
                                    dtIn.Columns.Add("project_city", Type.GetType("System.String"));
                                    dtIn.Columns.Add("project_state", Type.GetType("System.String"));
                                    dtIn.Columns.Add("project_zip", Type.GetType("System.String"));
                                    dtIn.Columns.Add("project_country", Type.GetType("System.String"));
                                    dtIn.Columns.Add("employee_status", Type.GetType("System.String"));
                                    dtIn.Columns.Add("project_location_status", Type.GetType("System.String"));
                                    dtIn.Columns.Add("occupation_status", Type.GetType("System.String"));

                                    // 2013-10-29: adding new columns to detail record
                                    dtIn.Columns.Add("WorkState", System.Type.GetType("System.String"));
                                    dtIn.Columns.Add("WorkCity", System.Type.GetType("System.String"));
                                    dtIn.Columns.Add("WorkZip", System.Type.GetType("System.String"));

                                    dtIn.Columns.Add("work_start_date", Type.GetType("System.String"));
                                    dtIn.Columns.Add("cost_code", Type.GetType("System.String"));
                                    dtIn.Columns.Add("first_name", Type.GetType("System.String"));
                                    dtIn.Columns.Add("last_name", Type.GetType("System.String"));
                                    dtIn.Columns.Add("middle_initial", Type.GetType("System.String"));
                                    dtIn.Columns.Add("employee_type", Type.GetType("System.String"));
                                    dtIn.Columns.Add("SSN", Type.GetType("System.String"));
                                    dtIn.Columns.Add("corp_name", Type.GetType("System.String"));
                                    dtIn.Columns.Add("corp_fed_id", Type.GetType("System.String"));
                                    dtIn.Columns.Add("phone1", Type.GetType("System.String"));
                                    dtIn.Columns.Add("gender", Type.GetType("System.String"));
                                    dtIn.Columns.Add("ethnicity", Type.GetType("System.String"));
                                    dtIn.Columns.Add("occ_code_in", Type.GetType("System.String"));
                                    dtIn.Columns.Add("flag", Type.GetType("System.String"));
                                    dtIn.Columns.Add("am_contract_type", Type.GetType("System.String"));
             */

                                    // DataGridViewSelectedRowCollection rows = dgvContractList.SelectedRows;
                                    String ClientId = String.Empty;
                                    String ProjectId = String.Empty;
                                    String ProjectName = String.Empty;
                                    String ClientName = String.Empty;
                                    String ContractId = String.Empty;
                                    String ContractName = String.Empty;
                                    
                                    
                                    if (dtContractList.Columns.Contains("idClient"))
                                        ClientId = dtContractList.Rows[0]["idClient"].ToString();
                                    else
                                        ClientId = dtContractList.Rows[0]["Client_Id"].ToString();
                                    if (dtContractList.Columns.Contains("idProject"))
                                        ProjectId = dtContractList.Rows[0]["idProject"].ToString();
                                    else
                                        ProjectId = dtContractList.Rows[0]["Project_Id"].ToString();

                                    ProjectName = dtContractList.Rows[0]["Proj_Name"].ToString();
                                    ClientName = dtContractList.Rows[0]["Client_Name"].ToString();
                                    ContractId = String.Empty;
                                    ContractName = String.Empty;

                                    String strOccCode = String.Empty;
                                    String strWCTypeCode = String.Empty;
                                    String strWCClassCode = String.Empty;
                                    String ideor_loan_out_corp = String.Empty;

                                    if (dtContractList.Columns.Contains("idContract"))
                                    {
                                        if (dtContractList.Rows[0]["idContract"] != null)
                                            ContractId = dtContractList.Rows[0]["idContract"].ToString();
                                    }
                                    if (dtContractList.Rows[0]["Contract_Name"] != null)
                                        ContractName = dtContractList.Rows[0]["Contract_Name"].ToString();

                                    // DataGridViewSelectedRowCollection rLocations = this.dgvProjectLocations.SelectedRows;
                                    
                                    String strLocationStreet = String.Empty;
                                    String strLocationCity = String.Empty;
                                    String strLocationState = String.Empty;
                                    String strLocationZip = String.Empty;
                                    String strLocationCountry = String.Empty;
                                    String strLocationLocalTaxCode = String.Empty;
                                    String strLocationName = String.Empty;
                                    String strLocationCode = String.Empty;
                                    if (dtProjectLocations.Rows.Count > 0)
                                    {
                                        strLocationStreet = dtProjectLocations.Rows[0]["address_1"].ToString();
                                        strLocationCity = dtProjectLocations.Rows[0]["city"].ToString();
                                        strLocationState = dtProjectLocations.Rows[0]["state"].ToString();
                                        strLocationZip = dtProjectLocations.Rows[0]["zip"].ToString();
                                        strLocationCountry = dtProjectLocations.Rows[0]["country"].ToString();
                                        strLocationLocalTaxCode = dtProjectLocations.Rows[0]["loc_local_tax_code"].ToString();
                                        strLocationName = dtProjectLocations.Rows[0]["loc_name"].ToString();
                                        strLocationCode = dtProjectLocations.Rows[0]["loc_code"].ToString();
                                    }
                                    
                                    DataTable dtTimecardsInitial = dtTimecardsIn.Copy();
                                    // dgvReviewInitial.DataSource = dtTimecardsInitial;

                                    // 2013-10-28: remove empty rows
                                    System.Console.WriteLine("rows before {0}", dtTimecardsIn.Rows.Count);

                                    dtNew = new DataTable();
                                    dtNew = dtTimecardsIn.Clone();
                                    dtNew.TableName = "Timecards";


                                    for (int i = 0; i < dtTimecardsIn.Rows.Count; i++)
                                    {
                                        //dtTimecardsIn.Rows[i]["pay_period"] = this.comboBox4.Text.Trim();
                                        dtTimecardsIn.Rows[i]["pay_period"] = "WK";
                                        if (dtTimecardsIn.Columns.Contains("idContract"))
                                            dtTimecardsIn.Rows[i]["idContract"] = ContractId;
                                        else
                                            dtTimecardsIn.Rows[i]["Contract_Id"] = ContractId;
                                        if (dtTimecardsIn.Columns.Contains("idClient"))
                                            dtTimecardsIn.Rows[i]["idClient"] = ClientId;
                                        else
                                            dtTimecardsIn.Rows[i]["Client_Id"] = ClientId;
                                        dtTimecardsIn.Rows[i]["Client_Name"] = ClientName;

                                        if (dtTimecardsIn.Columns.Contains("idProject"))
                                            dtTimecardsIn.Rows[i]["idProject"] = ProjectId;
                                        else
                                            dtTimecardsIn.Rows[i]["Project_Id"] = ProjectId;
                                        dtTimecardsIn.Rows[i]["contract_name"] = ContractName;
                                        dtTimecardsIn.Rows[i]["Proj_Name"] = ProjectName;
                                        dtTimecardsIn.Rows[i]["earnings_code"] = "10";
                                        // dtTimecardsIn.Rows[i]["earnings_code"] = strLocationStreet;
                                        dtTimecardsIn.Rows[i]["project_city"] = strLocationCity;
                                        dtTimecardsIn.Rows[i]["project_state"] = strLocationState;
                                        dtTimecardsIn.Rows[i]["project_zip"] = strLocationZip;
                                        dtTimecardsIn.Rows[i]["project_country"] = strLocationCountry;
                                        dtTimecardsIn.Rows[i]["FileName"] = this.FileName;
                                        dtTimecardsIn.Rows[i]["WorkCity"] = strLocationCity;
                                        dtTimecardsIn.Rows[i]["WorkState"] = strLocationState;
                                        dtTimecardsIn.Rows[i]["WorkZip"] = strLocationZip;

                                        // dtTimecardsIn.Rows[i]["earnings_code"] = strLocationLocalTaxCode;
                                        // dtTimecardsIn.Rows[i]["earnings_code"] = strLocationName;
                                        // dtTimecardsIn.Rows[i]["earnings_code"] = strLocationCode;

                                    }
                                    dtTimecardsIn.AcceptChanges();


                                    dtOriginal = new DataTable();
                                    dtOriginal = dtTimecardsIn.Copy();
                                    dtOriginal.TableName = "Timecards";
                                    String idContract = "0";
                                    DataTable dtFialkContracts = new DataTable();


                                    dtFialkContracts = this.GetBarryFialkContractTypes();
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
                                    // dgvOriginal.DataSource = dtOriginal;



                                    // /////////////////////////////////////////////////
                                    // 2013-11-13
                                    // Barry Fialk distinct code codes from import file
                                    // /////////////////////////////////////////////////
                                    // DataTable dtCostCodes = dtOriginal.DefaultView.ToTable("costcodes", true, "employee");
                                    //DataTable dtCostCodes = new DataTable();
                                    dtCostCodes = dtOriginal.Clone();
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
                                            // strWorkStartDate = dtWorkStart.ToString();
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
                                    dtCostCodes = distinctTable.Copy();
                                    // dgvCostCodes.DataSource = distinctTable;
                                    // dgvCostCodes.DataSource = dtCostCodes;
                                    System.Console.WriteLine("distinct cost codes rows={0}", distinctTable.Rows.Count);
                                    System.Console.WriteLine("distinct cost codes rows={0}", dtCostCodes.Rows.Count);
                                /*
                                    BarryFialkCostcode bfcc = new BarryFialkCostcode();
                                    bfcc.CostCodeInputTable = distinctTable;
                                    bfcc.TheParentForm = this;
                                    bfcc.ProjectLocationsInputTable = (DataTable) dgvProjectLocations.DataSource;
                                    bfcc.Show();
                                */
                                    return dtCostCodes;


        }

        public DataTable SetBasicProjectContractValues(DataTable dtIn)
        {
            // m_ContractList.WriteXml("c:\\" + m_ContractList.TableName + ".xml");
            /* 2013-12-14
                        admin_hours
                        admin_rate
                        blue_cross_insurance_amount
                        break_hours_1
                        break_hours_2
                        broadcast_holiday_7th
                        broadcast_hours
                        broadcast_rate
                        client_production_job_description
                        column_14
                        column_15
                        column_16
                        column_18
                        column_19
                        column_20
                        column_21
                        column_22
                        column_23
                        column_25
                        column_26
                        column_27
                        column_28
                        column_29
                        column_30
                        cost_code
                        cost_code_description
                        culinary_amount
                        department
                        double_time_hours
                        first_name
                        full_name
                        grand_total
                        hourly_rate
                        insurance_rate
                        last_name
                        meal_in_1
                        meal_in_2
                        meal_out_1
                        meal_out_2
                        middle_name
                        miscellaneous_pay_taxable
                        miscellanous_deduction
                        occupation
                        occupation_type
                        occ_code
                        overtime_hours
                        overtime_rate
                        per_diem_nontaxable
                        shift_cost
                        show_overtime_hours
                        show_overtime_rate
                        show_straight_rate
                        show_straight_time_hours
                        SSN
                        straight_time_hours
                        time_in
                        time_out
                        total_gross
                        total_hours
                        total_paid
                        total_shift_hours
                        vacation_pay_4_percent
                        work_end_date
                        work_start_date

             */
            String cperftype = String.Empty;
            String strEmployeeIDColumn = "EmployeeID";
            System.Console.WriteLine(this.ProjectId);

            if ((this.InputFormat.Trim().Equals("WB-WARN23")) || (InputFormat.Trim().Equals("Warner Brothers (Angel City)")) || (InputFormat.Trim().Equals("Warner Brothers (On-Air)")) || (InputFormat.Trim().Equals("WB-WARN23-AC")) || (InputFormat.Trim().Equals("WB-WARN23-OA")))
                strEmployeeIDColumn = "employee_id";
            DataTable dtEmployee = new DataTable();
            DataTable dtOut = new DataTable();
            dtOut = dtIn.Copy();
            
            m_EmployeeList = GetEmployee(this.m_idEor, "123456789", "");
            DataRow[] drFound = m_EmployeeList.Select(" SSN = '123456789' ");
            for (int i = 0; i < dtOut.Rows.Count; i++)
            {
                /*
                if (dtOut.Columns.Contains("work_start_date"))
                {
                    String strExcelDateTime = dtOut.Rows[i]["work_start_date"].ToString();
                    try
                    {
                        String strConvertedDateTime = Convert.ToDateTime(strExcelDateTime).ToString("yyyy-MM-dd");
                        dtOut.Rows[i]["work_start_date"] = strConvertedDateTime;
                    }
                    catch (Exception ex)
                    {
                        Double nExcelDateTime = Convert.ToDouble(strExcelDateTime);
                        String strConvertedDateTime = DateTime.FromOADate(nExcelDateTime).ToString();
                        dtOut.Rows[i]["work_start_date"] = strConvertedDateTime;
                    }
                }
                 * */
                String strCPJ = String.Empty;
                String strCPJDescription = String.Empty;
                if (dtOut.Columns.Contains("straight_time_hours"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["straight_time_hours"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["straight_time_hours"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }

                if (dtOut.Columns.Contains("ST HRS"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["ST HRS"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["ST HRS"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }
                if (dtOut.Columns.Contains("O/T HRS"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["O/T HRS"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["O/T HRS"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }
                if (dtOut.Columns.Contains("overtime_hours"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["overtime_hours"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["overtime_hours"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }
                if (dtOut.Columns.Contains("D/T HRS"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["D/T HRS"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["D/T HRS"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }
                if (dtOut.Columns.Contains("double_time_hours"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["double_time_hours"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["double_time_hours"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }
                if (dtOut.Columns.Contains("Total Hours"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["Total Hours"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["Total Hours"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }
                if (dtOut.Columns.Contains("total_hours"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["total_hours"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["total_hours"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }
                if (dtOut.Columns.Contains("total_paid"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["total_paid"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["total_paid"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }
                if (dtOut.Columns.Contains("shift_cost"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["shift_cost"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["shift_cost"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }

                if (dtOut.Columns.Contains("Per Diem"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["Per Diem"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["Per Diem"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }

                if (dtOut.Columns.Contains("Misc Pay"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["Misc Pay"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["Misc Pay"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }

                if (dtOut.Columns.Contains("Total Gross"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["Total Gross"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["Total Gross"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }



                if (dtOut.Columns.Contains("hourly_rate"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["hourly_rate"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["hourly_rate"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }

                if (dtOut.Columns.Contains("Shift Cost"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["Shift Cost"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["Shift Cost"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }

                if (dtOut.Columns.Contains("Total Shift"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["Total Shift"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["Total Shift"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }


                if (dtOut.Columns.Contains("Misc Deduction"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["Misc Deduction"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["Misc Deduction"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }

                if (dtOut.Columns.Contains("per_diem_nontaxable"))
                {
                    try
                    {
                        String strInput = dtOut.Rows[i]["per_diem_nontaxable"].ToString();
                        Decimal dIn = Math.Round(Convert.ToDecimal(strInput), 4);
                        dtOut.Rows[i]["per_diem_nontaxable"] = dIn;
                    }
                    catch (Exception ex99)
                    {
                        System.Console.WriteLine(ex99.Message);
                        System.Console.WriteLine(ex99.InnerException);
                    }
                }
                if (((dtOut.Columns.Contains("Project") || (dtOut.Columns.Contains("project_gl")) && (dtOut.Columns.Contains("client_production_job_description")) && (!dtOut.Columns.Contains("cpj")))))
                {
                     if (((dtOut.Columns.Contains("project_gl")) && (dtOut.Columns.Contains("client_production_job_description"))))
                     {
                        if (!String.IsNullOrEmpty(dtOut.Rows[i]["project_gl"].ToString()))
                        {
                            String strCPJFromProject = dtOut.Rows[i]["project_gl"].ToString();
                            dtOut.Rows[i]["client_production_job_description"] = dtOut.Rows[i]["project_gl"].ToString();
                        }
                     }
                    else 
                         if ((dtOut.Columns.Contains("Project")))
                         {
                            if (!String.IsNullOrEmpty(dtOut.Rows[i]["Project"].ToString()))
                            {
                                String strCPJFromProject = dtOut.Rows[i]["Project"].ToString();
                                dtOut.Rows[i]["client_production_job_description"] = dtOut.Rows[i]["Project"].ToString();
                            }
                         }
                }
                else if (!ClientId.Equals("10057") && ((dtOut.Columns.Contains("project_gl")) && (dtOut.Columns.Contains("client_production_job_description")) && (!dtOut.Columns.Contains("cpj"))))
                {
                    if (String.IsNullOrEmpty(dtOut.Rows[i]["client_production_job_description"].ToString()))
                    {
                        if (!String.IsNullOrEmpty(dtOut.Rows[i]["project_gl"].ToString()))
                        {
                            dtOut.Rows[i]["client_production_job_description"] = dtOut.Rows[i]["project_gl"];
                        }
                        else if (this.DefaultInterfaceFormatSettings != null)
                        {
                            if (String.IsNullOrEmpty(dtOut.Rows[i]["client_production_job_description"].ToString()))
                            {
                                if (this.DefaultInterfaceFormatSettings.Rows.Count > 0)
                                {
                                    strCPJ = this.DefaultInterfaceFormatSettings.Rows[0]["default_prod_job_num"].ToString();
                                    String strIDClient = dtOut.Rows[i]["idClient"].ToString();
                                    int client_id = 0;
                                    try
                                    {
                                        Convert.ToInt32(strIDClient);
                                    }
                                    catch
                                    {
                                        client_id = Convert.ToInt32(ClientId);
                                    }
                                    int idClient_prod_job_num = Get_idClient_prod_job_num(client_id, ref strCPJDescription, strCPJ);
                                    if (dtOut.Columns.Contains("idClient_prod_job_num"))
                                        dtOut.Rows[i]["idClient_prod_job_num"] = idClient_prod_job_num;
                                    else
                                        dtOut.Rows[i]["Client_prod_job_num_id"] = idClient_prod_job_num;
                                    dtOut.Rows[i]["client_production_job_description"] = strCPJDescription;
                                }
                            }
                        }
                    }
                    try
                    {
                        int client_id = Convert.ToInt32(dtOut.Rows[i]["idClient"].ToString());
                        // dtOut.Rows[i]["idClient_prod_job_num"] = Get_idClient_prod_job_num(client_id, dtOut.Rows[i]["client_production_job_description"].ToString(), out strCPJ);
                        int nCPJN_Id = Get_idClient_prod_job_num(client_id, dtOut.Rows[i]["client_production_job_description"].ToString(), out strCPJ);
                        try
                        {
                            dtOut.Rows[i]["idClient_prod_job_num"] = Convert.ToInt64(strCPJ);
                        }
                        catch (Exception ex99)
                        {
                            System.Console.WriteLine(ex99.Message);
                        }
                    }
                    catch (Exception ex1)
                    {
                        int client_id = Convert.ToInt32(this.ClientId);
                        dtOut.Rows[i]["idClient_prod_job_num"] = Get_idClient_prod_job_num(client_id, dtOut.Rows[i]["client_production_job_description"].ToString(), out strCPJ);
/*                        try
                        {
                            dtOut.Rows[i]["idClient_prod_job_num"] = Convert.ToInt64(strCPJ);
                        }
                        catch (Exception ex99)
                        {
                            System.Console.WriteLine(ex99.Message);
                        }
 */
                    }
                }
                else if (dtOut.Columns.Contains("cpj") && !dtOut.Columns.Contains("client_production_job_description"))
                {
                    int client_id = 0;

                    if(dtOut.Columns.Contains("idClient"))
                        client_id = Convert.ToInt32(dtOut.Rows[i]["idClient"].ToString());
                    else
                        client_id = Convert.ToInt32(dtOut.Rows[i]["Client_Id"].ToString());
                    strCPJ = dtOut.Rows[i]["cpj"].ToString();
                    int idClient_prod_job_num = Get_idClient_prod_job_num(client_id, ref strCPJDescription, strCPJ);
                    if (dtOut.Columns.Contains("idClient_prod_job_num"))
                        dtOut.Rows[i]["idClient_prod_job_num"] = idClient_prod_job_num;
                    else
                        dtOut.Rows[i]["Client_prod_job_num_id"] = idClient_prod_job_num;
                    dtOut.Rows[i]["client_production_job_description"] = strCPJDescription;
                }
                // else if (!dtOut.Columns.Contains("project_gl") && !dtOut.Columns.Contains("cpj") && dtOut.Columns.Contains("client_production_job_description"))
                else if (dtOut.Columns.Contains("client_production_job_description"))
                {
                    if (!String.IsNullOrEmpty(dtOut.Rows[i]["client_production_job_description"].ToString()))
                    {
                        strCPJ = String.Empty;
                        int client_id = 0;
                        if (dtOut.Columns.Contains("idClient"))
                        {
                            if (String.IsNullOrEmpty(dtOut.Rows[i]["idClient"].ToString()))
                            {
                                client_id = Convert.ToInt32(ClientId);
                            }
                            else
                            {
                                client_id = Convert.ToInt32(dtOut.Rows[i]["idClient"].ToString());
                            }
                        }
                        else
                        {
                            if (String.IsNullOrEmpty(dtOut.Rows[i]["Client_Id"].ToString()))
                            {
                                client_id = Convert.ToInt32(ClientId);
                            }
                            else
                            {
                                client_id = Convert.ToInt32(dtOut.Rows[i]["Client_Id"].ToString());
                            }
                        }

                        strCPJDescription = dtOut.Rows[i]["client_production_job_description"].ToString();
                        int idClient_prod_job_num = Get_idClient_prod_job_num(client_id, strCPJDescription, out strCPJ);
                        if (dtOut.Columns.Contains("idClient_prod_job_num"))
                        {
                            try
                            {
                                dtOut.Rows[i]["idClient_prod_job_num"] = Convert.ToInt64(strCPJ);
                            }
                            catch (Exception ex99)
                            {
                                dtOut.Rows[i]["idClient_prod_job_num"] = idClient_prod_job_num;
                            }
                        }
                        else
                        {
                            try
                            {
                                dtOut.Rows[i]["Client_prod_job_num_id"] = Convert.ToInt64(strCPJ);
                            }
                            catch (Exception ex99)
                            {
                                dtOut.Rows[i]["Client_prod_job_num_id"] = idClient_prod_job_num;
                            }
                        }
                    }
                    else if (this.DefaultInterfaceFormatSettings != null)
                    {
                        if (this.DefaultInterfaceFormatSettings.Rows.Count > 0)
                        {
                            strCPJ = this.DefaultInterfaceFormatSettings.Rows[0]["default_prod_job_num"].ToString();
                            int client_id = 0;
                            try
                            {
                                if (dtOut.Columns.Contains("idClient"))
                                    client_id = Convert.ToInt32(dtOut.Rows[i]["idClient"].ToString());
                                else
                                    client_id = Convert.ToInt32(dtOut.Rows[i]["Client_id"].ToString());
                            }
                            catch 
                            {
                                client_id = Convert.ToInt32(ClientId);
                            }
                            int idClient_prod_job_num = Get_idClient_prod_job_num(client_id, ref strCPJDescription, strCPJ);
                            if (dtOut.Columns.Contains("idClient_prod_job_num"))
                                dtOut.Rows[i]["idClient_prod_job_num"] = idClient_prod_job_num;
                            else
                            {
                                try
                                {
                                    dtOut.Rows[i]["Client_prod_job_num_id"] = Convert.ToInt64(strCPJ); // idClient_prod_job_num;
                                }
                                catch (Exception ex99)
                                {
                                    dtOut.Rows[i]["Client_prod_job_num_id"] = idClient_prod_job_num;
                                }
                            }
                            dtOut.Rows[i]["client_production_job_description"] = strCPJDescription;
                            // System.Console.WriteLine("CPJ:(1): = {0}", dtOut.Rows[i]["idClient_prod_job_num"].ToString());
                        }
                    }
                }
                else if (this.DefaultInterfaceFormatSettings != null)
                {
                    if (this.DefaultInterfaceFormatSettings.Rows.Count > 0)
                    {
                        strCPJ = this.DefaultInterfaceFormatSettings.Rows[0]["default_prod_job_num"].ToString();
                        int client_id = 0;
                        if (dtOut.Columns.Contains("idClient"))
                            client_id = Convert.ToInt32(dtOut.Rows[i]["idClient"].ToString());
                        else
                            client_id = Convert.ToInt32(dtOut.Rows[i]["Client_Id"].ToString());
                        int idClient_prod_job_num = Get_idClient_prod_job_num(client_id, ref strCPJDescription, strCPJ);
                        if (dtOut.Columns.Contains("idClient_prod_job_num"))
                            dtOut.Rows[i]["idClient_prod_job_num"] = idClient_prod_job_num;
                        else
                            dtOut.Rows[i]["Client_prod_job_num_id"] = idClient_prod_job_num;
                        dtOut.Rows[i]["client_production_job_description"] = strCPJDescription;
                    }
                }
                // System.Console.WriteLine("CPJ:(2): = {0}", dtOut.Rows[i]["idClient_prod_job_num"].ToString());
                if ((dtOut.Columns.Contains("job_gl")) && (dtOut.Columns.Contains("cost_code_description")))
                {
                    if (String.IsNullOrEmpty(dtOut.Rows[i]["cost_code_description"].ToString()))
                    {
                        dtOut.Rows[i]["cost_code_description"] = dtOut.Rows[i]["job_gl"];
                    }
                }


                else if ((dtOut.Columns.Contains("cost_code")) && (dtOut.Columns.Contains("cost_code_description")))
                {
                    if ((!String.IsNullOrEmpty(dtOut.Rows[i]["cost_code_description"].ToString()))
                        &&
                        (String.IsNullOrEmpty(dtOut.Rows[i]["cost_code"].ToString())))
                    {
                        String strCodeCode = GetCostCodeFromDescription(dtOut.Rows[i]["cost_code_description"].ToString());
                        if (!String.IsNullOrEmpty(strCodeCode))
                        {
                            dtOut.Rows[i]["cost_code"] = strCodeCode;
                        }
                        else
                        {
                            // need to insert new code code;
                        }
                    }
                }


                if (dtOut.Columns.Contains("SSN"))
                {
                    String strFindSSN = " SSN= '" + dtOut.Rows[i]["SSN"].ToString().Trim() + "' ";
                    if ((this.InputFormat.Trim().Equals("WB-WARN23")) || (InputFormat.Trim().Equals("Warner Brothers (Angel City)") || (InputFormat.Trim().Equals("WB-WARN23-AC"))))
                    {
                        strFindSSN = " home_venue = 'AC-" + dtOut.Rows[i]["SSN"].ToString().Trim() + "' ";
                    }
                    else if ((InputFormat.Trim().Equals("Warner Brothers (On-Air)") || InputFormat.Trim().Equals("WB-WARN23-OA")))
                    {
                        strFindSSN = " home_venue = 'OA-" + dtOut.Rows[i]["SSN"].ToString().Trim() + "' ";
                    }
                    else
                    {
                        dtOut.Rows[i]["SSN"] = dtOut.Rows[i]["SSN"].ToString().Replace("-", "");
                        strFindSSN = strFindSSN.Replace("-", "");
                    }
                    if (dtOut.Columns.Contains("cempno")) dtOut.Rows[i]["cempno"] = dtOut.Rows[i]["SSN"];
                    drFound = m_EmployeeList.Select(strFindSSN);
                    if (drFound.Length == 0)
                    {
                        if (dtOut.Columns.Contains(strEmployeeIDColumn))
                        {
                            dtEmployee = GetEmployee(this.m_idEor, dtOut.Rows[i]["SSN"].ToString().Trim(), dtOut.Rows[i][strEmployeeIDColumn].ToString().Trim());
                            if (dtEmployee.Rows.Count == 0)
                            {
                                if ((dtOut.Rows[i]["SSN"].ToString().Trim().Length == 9) && (!IsAlpha(dtOut.Rows[i]["SSN"].ToString().Trim())))
                                {
                                    dtOut.Rows[i]["employee_status"] = "Not found: " + strFindSSN;
                                    AddError(0, strFindSSN, "Need to add employee to master file", DateTime.Now.ToShortDateString(), 0, "", "");
                                    m_InvalidEmployeeList.Add("Not Found: " + strFindSSN);
                                }
                                else
                                {
                                    dtOut.Rows[i]["employee_status"] = "Not found: Alternate Employee ID=" + dtOut.Rows[i]["EmployeeID"].ToString().Trim();
                                    AddError(0, "Alternate Employee ID=" + dtOut.Rows[i]["EmployeeID"].ToString().Trim(), "Need to add employee to master file", DateTime.Now.ToShortDateString(), 0, "", "");
                                    m_InvalidEmployeeList.Add("Not Found: Alternate Employee ID=" + dtOut.Rows[i]["SSN"].ToString().Trim());
                                }
                                /* fixme alternate_employee_id */
                                
                            }
                        }
                        else
                        {
                            dtEmployee = GetEmployee(this.m_idEor, dtOut.Rows[i]["SSN"].ToString().Trim(), dtOut.Rows[i]["EmployeeID"].ToString().Trim());
                            if (dtEmployee.Rows.Count == 0)
                            {
                                dtOut.Rows[i]["employee_status"] = "Not found: " + dtOut.Rows[i]["SSN"].ToString().Trim();
                            }

                        }
                        for (int j = 0; j < dtEmployee.Rows.Count; j++)
                        {
                            if (dtEmployee.Rows[j]["marital_status"] == DBNull.Value)
                            {
                                dtEmployee.Rows[j]["marital_status"] = "S";
                                dtEmployee.AcceptChanges();
                            }
                            if (dtEmployee.Rows[j]["allowances"] == DBNull.Value)
                            {
                                dtEmployee.Rows[j]["allowances"] = 0;
                                dtEmployee.AcceptChanges();
                            }
                            /*
                            for (int k = 0; k < dtEmployee.Columns.Count; k++)
                            {
                                if (dtEmployee.Rows[j][k] == DBNull.Value)
                                {
                                    if (dtEmployee.Columns[k].GetType() == Type.GetType("System.String"))
                                        dtEmployee.Rows[j][k] = "";
                                    else if (dtEmployee.Columns[k].GetType() == Type.GetType("System.Int32"))
                                        dtEmployee.Rows[j][k] = 0;
                                    else if (dtEmployee.Columns[k].GetType() == Type.GetType("System.Int64"))
                                        dtEmployee.Rows[j][k] = 0;
                                    else if (dtEmployee.Columns[k].GetType() == Type.GetType("System.Decimal"))
                                        dtEmployee.Rows[j][k] = 0M;
                                    else System.Console.WriteLine("dbnull.Value found for type {0}, column_name{1}", dtEmployee.Columns[k].GetType(), dtEmployee.Columns[k]);
                                }
                            }
                             */
                            DataRow drExport = dtEmployee.Rows[j];
                            try
                            {
                                m_EmployeeList.ImportRow(drExport);
                                
                                dtOut.Rows[i]["SSN"] = drExport["SSN"];
                                if (dtOut.Columns.Contains("home_address_1"))
                                {
                                    if (drExport.Table.Columns.Contains("address_1"))
                                        dtOut.Rows[i]["home_address_1"] = drExport["address_1"];
                                    else
                                        dtOut.Rows[i]["home_address_1"] = drExport["Addr_Line_1"];
                                }
                                if (dtOut.Columns.Contains("home_address_2"))
                                {
                                    if (drExport.Table.Columns.Contains("address_2"))
                                        dtOut.Rows[i]["home_address_2"] = drExport["address_2"];
                                    else
                                        dtOut.Rows[i]["home_address_2"] = drExport["Addr_Line_2"];
                                }
                                if (dtOut.Columns.Contains("home_city"))
                                {
                                    dtOut.Rows[i]["home_city"] = drExport["city"];
                                }
                                if (dtOut.Columns.Contains("home_state"))
                                {
                                    dtOut.Rows[i]["home_state"] = drExport["state"];
                                }
                                if (dtOut.Columns.Contains("home_zip"))
                                {
                                    dtOut.Rows[i]["home_zip"] = drExport["zip"];
                                }
                                if (dtOut.Columns.Contains("home_country"))
                                {
                                    dtOut.Rows[i]["home_country"] = drExport["country"];
                                }

                            }
                            catch (Exception exImportRow)
                            {
                                System.Console.WriteLine(exImportRow.Message);
                                System.Console.WriteLine(exImportRow.Source);
                                System.Console.WriteLine(exImportRow.StackTrace);

                            }
                            System.Console.WriteLine("employee count = {0}", m_EmployeeList.Rows.Count);
                        }
                    }
                    else
                    {
                        if (drFound != null)
                        {
                            //String strFindSSN = " SSN= '" + dtOut.Rows[i]["SSN"].ToString().Trim() + "' ";
                            //drFound = m_EmployeeList.Select(strFindSSN);
                            if (drFound.Length > 0)
                            {
                                if (dtOut.Columns.Contains("SSN"))
                                {
                                    dtOut.Rows[i]["SSN"] = drFound[0][5];
                                }
                                if (dtOut.Columns.Contains("home_address_1"))
                                {
                                    dtOut.Rows[i]["home_address_1"] = drFound[0][8];
                                }
                                if (dtOut.Columns.Contains("home_address_2"))
                                {
                                    dtOut.Rows[i]["home_address_2"] = drFound[0][9];
                                }
                                if (dtOut.Columns.Contains("home_city"))
                                {
                                    dtOut.Rows[i]["home_city"] = drFound[0][10];
                                }
                                if (dtOut.Columns.Contains("home_state"))
                                {
                                    dtOut.Rows[i]["home_state"] = drFound[0][11];
                                }
                                if (dtOut.Columns.Contains("home_zip"))
                                {
                                    dtOut.Rows[i]["home_zip"] = drFound[0][12].ToString().Trim().PadRight(14).Substring(0, 5);
                                }
                                if (dtOut.Columns.Contains("home_country"))
                                {
                                    dtOut.Rows[i]["home_country"] = drFound[0][13];
                                }
                            }
                        }
                    }
                }
                if (dtOut.Columns.Contains("input_format")) dtOut.Rows[i]["input_format"] = this.InputFormat;
                if (
                    (this.InputFormat.Trim().Equals("WB-WARN23-DM")) ||
                    (m_InputFormat.Trim().Equals("Warner Brothers (Angel City)", StringComparison.InvariantCultureIgnoreCase))
                    ||
                    (m_InputFormat.Trim().Equals("WB-WARN23-AC", StringComparison.InvariantCultureIgnoreCase))
                    ||
                    (m_InputFormat.Trim().Equals("Warner Brothers (On-Air)", StringComparison.InvariantCultureIgnoreCase))
                    ||
                    (m_InputFormat.Trim().Equals("WB-WARN23-OA", StringComparison.InvariantCultureIgnoreCase))
                    )
                {
                    String strContractFilter = " Proj_Name = '" + dtOut.Rows[i]["work_department"].ToString().ToUpper() + "' ";

                    drFound = m_ContractList.Select(strContractFilter);
                    if (drFound.Length > 0)
                    {
                        /* 2013-12-10
                        if (dtOut.Columns.Contains("idContract")) dtOut.Rows[i]["idContract"] = Convert.ToInt32(this.ContractId);
                        if (dtOut.Columns.Contains("contract_name")) dtOut.Rows[i]["contract_name"] = this.ContractName;
                        if (dtOut.Columns.Contains("idProject")) dtOut.Rows[i]["idProject"] = Convert.ToInt32(this.ProjectId);
                        if (dtOut.Columns.Contains("Proj_Name")) dtOut.Rows[i]["Proj_Name"] = this.ProjectName;
                        if (dtOut.Columns.Contains("idClient")) dtOut.Rows[i]["idClient"] = Convert.ToInt32(this.ClientId);
                        if (dtOut.Columns.Contains("Client_Name")) dtOut.Rows[i]["Client_Name"] = this.ClientName;
                         */
                        if (dtOut.Columns.Contains("idContract")) dtOut.Rows[i]["idContract"] = Convert.ToInt32(drFound[0][9]);
                        if (dtOut.Columns.Contains("Contract_Id")) dtOut.Rows[i]["Contract_Id"] = Convert.ToInt32(drFound[0][9]);
                        if (dtOut.Columns.Contains("contract_name")) dtOut.Rows[i]["contract_name"] = drFound[0][10];
                        if (dtOut.Columns.Contains("idProject")) dtOut.Rows[i]["idProject"] = Convert.ToInt32(drFound[0][3]);
                        if (dtOut.Columns.Contains("Project_Id")) dtOut.Rows[i]["Project_Id"] = Convert.ToInt32(drFound[0][3]);
                        if (dtOut.Columns.Contains("Proj_Name")) dtOut.Rows[i]["Proj_Name"] = drFound[0][4];
                        if (dtOut.Columns.Contains("idClient")) dtOut.Rows[i]["idClient"] = Convert.ToInt32(drFound[0][0]);
                        if (dtOut.Columns.Contains("Client_Id")) dtOut.Rows[i]["Client_Id"] = Convert.ToInt32(drFound[0][0]);
                        if (dtOut.Columns.Contains("Client_Name")) dtOut.Rows[i]["Client_Name"] = drFound[0][2];
                    }
                    else
                    {
                    // CWTV.com this group of employees use to be in New Media
                        if (dtOut.Rows[i]["work_department"].ToString().ToUpper().Equals("NEW MEDIA"))
                        {
                            strContractFilter = " Proj_Name = 'Digital Media' ";
                            drFound = m_ContractList.Select(strContractFilter);
                            if (drFound.Length > 0)
                            {
                                /* 2013-12-10
                                if (dtOut.Columns.Contains("idContract")) dtOut.Rows[i]["idContract"] = Convert.ToInt32(this.ContractId);
                                if (dtOut.Columns.Contains("contract_name")) dtOut.Rows[i]["contract_name"] = this.ContractName;
                                if (dtOut.Columns.Contains("idProject")) dtOut.Rows[i]["idProject"] = Convert.ToInt32(this.ProjectId);
                                if (dtOut.Columns.Contains("Proj_Name")) dtOut.Rows[i]["Proj_Name"] = this.ProjectName;
                                if (dtOut.Columns.Contains("idClient")) dtOut.Rows[i]["idClient"] = Convert.ToInt32(this.ClientId);
                                if (dtOut.Columns.Contains("Client_Name")) dtOut.Rows[i]["Client_Name"] = this.ClientName;
                                 */
                                if (dtOut.Columns.Contains("idContract")) dtOut.Rows[i]["idContract"] = Convert.ToInt32(drFound[0][9]);
                                if (dtOut.Columns.Contains("Contract_Id")) dtOut.Rows[i]["Contract_Id"] = Convert.ToInt32(drFound[0][9]);
                                if (dtOut.Columns.Contains("contract_name")) dtOut.Rows[i]["contract_name"] = drFound[0][10];
                                if (dtOut.Columns.Contains("idProject")) dtOut.Rows[i]["idProject"] = Convert.ToInt32(drFound[0][3]);
                                if (dtOut.Columns.Contains("Project_Id")) dtOut.Rows[i]["Project_Id"] = Convert.ToInt32(drFound[0][3]);
                                if (dtOut.Columns.Contains("Proj_Name")) dtOut.Rows[i]["Proj_Name"] = drFound[0][4];
                                if (dtOut.Columns.Contains("idClient")) dtOut.Rows[i]["idClient"] = Convert.ToInt32(drFound[0][0]);
                                if (dtOut.Columns.Contains("Client_Id")) dtOut.Rows[i]["Client_Id"] = Convert.ToInt32(drFound[0][0]);
                                if (dtOut.Columns.Contains("Client_Name")) dtOut.Rows[i]["Client_Name"] = drFound[0][2];
                            }
                        }
                    }
                }
                else
                {
                    if (dtOut.Columns.Contains("idContract")) dtOut.Rows[i]["idContract"] = ContractId;
                    if (dtOut.Columns.Contains("Contract_Id")) dtOut.Rows[i]["Contract_Id"] = ContractId;
                    if (dtOut.Columns.Contains("contract_name")) dtOut.Rows[i]["contract_name"] = ContractName;
                    if (dtOut.Columns.Contains("idEor")) dtOut.Rows[i]["idEor"] = this.m_idEor;
                    if (dtOut.Columns.Contains("Eor_Id")) dtOut.Rows[i]["Eor_Id"] = this.m_idEor;
                    try
                    {
                        Int32 idProject = Convert.ToInt32(ProjectId);
                        if (dtOut.Columns.Contains("idProject")) dtOut.Rows[i]["idProject"] = idProject;
                        if (dtOut.Columns.Contains("Project_Id")) dtOut.Rows[i]["Project_Id"] = idProject;
                    }
                    catch (Exception ex1)
                    {
                        System.Console.WriteLine(ex1.Message);
                        System.Console.WriteLine(ex1.StackTrace);
                    }
                    if (dtOut.Columns.Contains("Proj_Name")) dtOut.Rows[i]["Proj_Name"] = ProjectName;
                    if (dtOut.Columns.Contains("idClient")) dtOut.Rows[i]["idClient"] = ClientId;
                    if (dtOut.Columns.Contains("Client_Id")) dtOut.Rows[i]["Client_Id"] = ClientId;
                    if (dtOut.Columns.Contains("Client_Name")) dtOut.Rows[i]["Client_Name"] = ClientName;
                }
                /*
                if (dtOut.Columns.Contains("pay_period"))
                {
                    if (String.IsNullOrEmpty(dtOut.Rows[i]["pay_period"].ToString()))
                    {
                        if (m_PayPeriod.Trim().Length == 0)
                        {
                            dtOut.Rows[i]["pay_period"] = "BW";
                        }
                        else
                        {
                            dtOut.Rows[i]["pay_period"] = m_PayPeriod.Trim();
                        }
                    }
                }
                 */
                if (dtOut.Columns.Contains("nunits"))
                {
                    if (String.IsNullOrEmpty(dtOut.Rows[i]["nunits"].ToString()))
                    {
                        if (dtOut.Columns.Contains("Hours"))
                        {
                            dtOut.Rows[i]["nunits"] = "0" + dtOut.Rows[i]["Hours"].ToString().Trim();
                        }
                        else if (dtOut.Columns.Contains("straight_time_hours"))
                        {
                            dtOut.Rows[i]["nunits"] = dtOut.Rows[i]["straight_time_hours"].ToString().Trim();
                        }
                        else 
                        {
                            dtOut.Rows[i]["nunits"] = "1";
                        }
                    }
                }
                else if (dtOut.Columns.Contains("work_units"))
                {
                    if (dtOut.Rows[i]["work_units"].ToString().Trim().Length == 0)
                    {
                        dtOut.Rows[i]["work_units"] = 1.00;
                    }
                }
                if (dtOut.Columns.Contains("pay_period"))
                {
                    if (dtOut.Rows[i]["pay_period"].ToString().Trim().Length == 0)
                    {
                        dtOut.Rows[i]["pay_period"] = this.PayPeriod;
                    }
                }

                // nscale
                if (dtOut.Columns.Contains("nscale"))
                {
                    if (dtOut.Columns.Contains("scale_rate"))
                    {
                        if (String.IsNullOrEmpty(dtOut.Rows[i]["scale_rate"].ToString()))
                        {
                            dtOut.Rows[i]["scale_rate"] = dtOut.Rows[i]["nscale"];
                        }
                        else
                        {
                            if (dtOut.Columns.Contains("Pay Code"))
                            {
                                if (dtOut.Rows[i]["Pay Code"].ToString().Trim().Equals("010"))
                                {
                                    dtOut.Rows[i]["scale_rate"] = "1.5";
                                }
                                else dtOut.Rows[i]["scale_rate"] = "1.0";
                            }
                            else if (dtOut.Columns.Contains("earnings_code"))
                            {
                                if (dtOut.Rows[i]["earnings_code"].ToString().Trim().Equals("010"))
                                {
                                    dtOut.Rows[i]["scale_rate"] = "1.5";
                                }
                                else dtOut.Rows[i]["scale_rate"] = "1.0";
                            }

                            else dtOut.Rows[i]["scale_rate"] = "1.0";
                        }
                    }
                }
                else if (dtOut.Columns.Contains("scale_rate"))
                {
                    if (String.IsNullOrEmpty(dtOut.Rows[i]["scale_rate"].ToString()))
                    {
                        dtOut.Rows[i]["scale_rate"] = "1.0";
                        if (dtOut.Columns.Contains("Pay Code"))
                        {
                            if (dtOut.Rows[i]["Pay Code"].ToString().Trim().Equals("010"))
                            {
                                dtOut.Rows[i]["scale_rate"] = "1.5";
                            }
                            // else dtOut.Rows[i]["scale_rate"] = "1.0";
                        }
                        else if (dtOut.Columns.Contains("earnings_code"))
                        {
                            if (dtOut.Rows[i]["earnings_code"].ToString().Trim().Equals("010"))
                            {
                                dtOut.Rows[i]["scale_rate"] = "1.5";
                            }
                            // else dtOut.Rows[i]["scale_rate"] = "1.0";
                        }
                        // else dtOut.Rows[i]["scale_rate"] = "1.0";

                    }
                    else
                    {
                        if (dtOut.Columns.Contains("Pay Code"))
                        {
                            if (dtOut.Rows[i]["Pay Code"].ToString().Trim().Equals("010"))
                            {
                                dtOut.Rows[i]["scale_rate"] = "1.5";
                            }
                            // else dtOut.Rows[i]["scale_rate"] = "1.0";
                        }
                        // else dtOut.Rows[i]["scale_rate"] = "1.0";
                        else if (dtOut.Columns.Contains("earnings_code"))
                        {
                            if (dtOut.Rows[i]["earnings_code"].ToString().Trim().Equals("010"))
                            {
                                dtOut.Rows[i]["scale_rate"] = "1.5";
                            }
                            // else dtOut.Rows[i]["scale_rate"] = "1.0";
                        }
                        // else dtOut.Rows[i]["scale_rate"] = "1.0";

                    }
                }

                if (dtOut.Columns.Contains("earnings_code"))
                {
                    if (String.IsNullOrEmpty(dtOut.Rows[i]["earnings_code"].ToString()))
                    {
                        if (dtOut.Columns.Contains("Pay Code"))
                        {
                            dtOut.Rows[i]["earnings_code"] = dtOut.Rows[i]["Pay Code"];
                        }
                        else
                        {
                            dtOut.Rows[i]["earnings_code"] = " ";
                        }
                    }
                    if (dtOut.Rows[i]["earnings_code"].ToString().Trim().Length == 0)
                    {
                        switch (dtOut.Rows[i]["scale_rate"].ToString().Trim())
                        {
                            case "1.5":
                                dtOut.Rows[i]["earnings_code"] = "15";
                                break;
                            case "2":
                            case "2.0":
                                dtOut.Rows[i]["earnings_code"] = "20";
                                break;
                            case "2.5":
                                dtOut.Rows[i]["earnings_code"] = "25";
                                break;
                            case "3":
                            case "3.0":
                                dtOut.Rows[i]["earnings_code"] = "30";
                                break;
                            case "3.5":
                                dtOut.Rows[i]["earnings_code"] = "35";
                                break;
                            default:
                                dtOut.Rows[i]["earnings_code"] = "10";
                                break;
                        }
                    }
                }


                /*
                Decimal nScale = Convert.ToDecimal(InputTable.Rows[i]["nscale"].ToString().Trim());
                switch (nScale)
                {
                    case 1.0M:
                        dtOut.Rows[i]["cpaytype"] = "10";
                        ;
                    case 1.5M:
                        dtOut.Rows[i]["cpaytype"] = "15";
                        ;
                    case 2.0M:
                        dtOut.Rows[i]["cpaytype"] = "20";
                        ;
                    case 2.5M:
                        dtOut.Rows[i]["cpaytype"] = "15";
                        ;
                    case 3.5M:
                        dtOut.Rows[i]["cpaytype"] = "30";
                        ;
                    default:
                        dtOut.Rows[i]["cpaytype"] = "10";
                        ;
                }
                */

                if (dtOut.Columns.Contains("Description")) dtOut.Rows[i]["Description"] = m_Description;
                if (dtOut.Columns.Contains("FileName")) dtOut.Rows[i]["FileName"] = m_FileName;

                if ((dtOut.Columns.Contains("idProject")) || (dtOut.Columns.Contains("Project_Id")))
                {
                    String strProjectColumnId = String.Empty;
                    if (dtOut.Columns.Contains("idProject")) strProjectColumnId = "idProject";
                    else strProjectColumnId = "Project_Id";
                    // System.Console.WriteLine("{0} {1}", dtOut.Rows[i]["idProject"], dtOut.Rows[i]["idProject"].ToString());
                    if (dtOut.Rows[i][strProjectColumnId] != null)
                    {
                        if (dtOut.Columns.Contains("project_zip") && (m_WorkZip != null))
                        {
                            String strProjectId = dtOut.Rows[i][strProjectColumnId].ToString();
                            if (strProjectId.Length == 0)
                            {
                                strProjectId = m_ProjectId;
                            }
                            DataTable dtProject = this.GetProjectLocation(Convert.ToInt32(strProjectId), m_WorkZip);

                            if (dtProject != null)
                            {
                                if (dtProject.Rows.Count > 0)
                                {
                                    if (dtProject.Columns.Contains("project_street")) m_WorkStreet = dtProject.Rows[0]["project_street"].ToString();
                                    if (dtProject.Columns.Contains("project_city")) m_WorkCity = dtProject.Rows[0]["project_city"].ToString();
                                    if (dtProject.Columns.Contains("project_state")) m_WorkState = dtProject.Rows[0]["project_state"].ToString();
                                    if (dtProject.Columns.Contains("project_zip")) m_WorkZip = dtProject.Rows[0]["project_zip"].ToString();
                                    if (dtProject.Columns.Contains("project_country")) m_WorkCountry = dtProject.Rows[0]["project_country"].ToString();
                                }
                            }
                            
                            if (dtOut.Columns.Contains("project_street")) dtOut.Rows[i]["project_street"] = m_WorkStreet;
                            if (dtOut.Columns.Contains("project_city")) dtOut.Rows[i]["project_city"] = m_WorkCity;
                            if (dtOut.Columns.Contains("project_state")) dtOut.Rows[i]["project_state"] = m_WorkState;
                            if (dtOut.Columns.Contains("project_zip")) dtOut.Rows[i]["project_zip"] = m_WorkZip;
                            if (dtOut.Columns.Contains("project_country")) dtOut.Rows[i]["project_country"] = m_WorkCountry;
                        }
                    }
                    else
                    {
                        if (dtOut.Columns.Contains("project_street")) dtOut.Rows[i]["project_street"] = m_WorkStreet;
                        if (dtOut.Columns.Contains("project_city")) dtOut.Rows[i]["project_city"] = m_WorkCity;
                        if (dtOut.Columns.Contains("project_state")) dtOut.Rows[i]["project_state"] = m_WorkState;
                        if (dtOut.Columns.Contains("project_zip")) dtOut.Rows[i]["project_zip"] = m_WorkZip;
                        if (dtOut.Columns.Contains("project_country")) dtOut.Rows[i]["project_country"] = m_WorkCountry;
                    }
                }
                if (dtOut.Columns.Contains("employee_status")) dtOut.Rows[i]["employee_status"] = String.Empty;
                if (dtOut.Columns.Contains("project_location_status")) dtOut.Rows[i]["project_location_status"] = String.Empty;
                if ((dtOut.Columns.Contains("occupation")) || (dtOut.Columns.Contains("Work Type Desc")) || (dtOut.Columns.Contains("CpayType")) || (dtOut.Columns.Contains("EarnCode")))
                {
                    String strOccCode = String.Empty, strWCTypeCode = String.Empty;
                    String strOccupation = String.Empty;
                    String strUnionId = "NON";
                    if (dtOut.Columns.Contains("union_code"))
                    {
                        strUnionId = dtOut.Rows[i]["union_code"].ToString().Trim();
                    }

                    if (dtOut.Columns.Contains("occupation"))
                    {

                        strOccupation = GetCapsPayOccupationCode(dtOut.Rows[i]["Occupation"].ToString().Trim(), Convert.ToInt32(ContractId), out strOccCode, out strWCTypeCode,ref strUnionId);
                        if (String.IsNullOrEmpty(strOccupation))
                        {
                            try
                            {
                                int nNewUnionId = Convert.ToInt32(strUnionId);
                                strUnionId = nNewUnionId.ToString().Trim();
                                strOccupation = GetCapsPayOccupationCode(dtOut.Rows[i]["Occupation"].ToString().Trim(), Convert.ToInt32(ContractId), out strOccCode, out strWCTypeCode, ref strUnionId);
                                dtOut.Rows[i]["performance_type"] = strOccupation;
                            }
                            catch(Exception ex)
                            {
                                dtOut.Rows[i]["occupation_status"] = "Not found: " + dtOut.Rows[i]["Occupation"].ToString().Trim();
                           }
                        }
                        else
                        {
                            dtOut.Rows[i]["performance_type"] = strOccupation;
                        }
                    }
                    else if ((dtOut.Columns.Contains("cpaytype")) || (dtOut.Columns.Contains("work_description")) || (dtOut.Columns.Contains("EarnCode")))
                    {
                        if ((this.InputFormat.Trim().Equals("WB-WARN23")) || (InputFormat.Trim().Equals("Warners Brothers (Angel City)")) || (InputFormat.Trim().Equals("WB-WARN23-AC")))
                        {
                            // System.Console.WriteLine("CpayType = {0}\n", dtOut.Rows[i]["CpayType"].ToString().Trim());
                            strOccCode = GetCapsPayOccupationCode(dtOut.Rows[i]["project_name"].ToString().Trim() + "-" + dtOut.Rows[i]["cpaytype"].ToString().Trim(), Convert.ToInt32(ContractId), out strOccCode, out strWCTypeCode, ref strUnionId);
                            if (!String.IsNullOrEmpty(strOccCode))
                            {
                                // dtOut.Rows[i]["performance_type"] = GetCapsPayOccupationCode(dtOut.Rows[i]["CpayType"].ToString().Trim(), Convert.ToInt32(ContractId), out strOccCode, out strWCTypeCode, out strUnionId);
                                dtOut.Rows[i]["performance_type"] = strOccCode;
                                
                            }
                            else
                            {
                                // 2014-08-22:  add check additional occupation code check
                                strOccCode = GetCapsPayOccupationCode(dtOut.Rows[i]["cpaytype"].ToString().Trim(), Convert.ToInt32(ContractId), out strOccCode, out strWCTypeCode, ref strUnionId);
                                if (!String.IsNullOrEmpty(strOccCode))
                                {
                                    // dtOut.Rows[i]["performance_type"] = GetCapsPayOccupationCode(dtOut.Rows[i]["CpayType"].ToString().Trim(), Convert.ToInt32(ContractId), out strOccCode, out strWCTypeCode, out strUnionId);
                                    dtOut.Rows[i]["performance_type"] = strOccCode;

                                }
                                else
                                {
                                    dtOut.Rows[i]["occupation_status"] = "Not found: " + dtOut.Rows[i]["CpayType"].ToString().Trim();
                                }
                            }
                        }
                        else
                        {
                            System.Console.WriteLine("CpayType = {0}\n", dtOut.Rows[i]["EarnCode"].ToString().Trim());
                            // strOccupation = GetCapsPayOccupationCode(dtOut.Rows[i]["EarnCode"].ToString().Trim(), Convert.ToInt32(ContractId), out strOccCode, out strWCTypeCode, out strUnionId);
                            strOccCode = GetCapsPayOccupationCode(dtOut.Rows[i]["project_name"].ToString().Trim() + "-" + dtOut.Rows[i]["cpaytype"].ToString().Trim(), Convert.ToInt32(ContractId), out strOccCode, out strWCTypeCode, ref strUnionId);
                            if (!String.IsNullOrEmpty(strOccCode))
                            {
                                dtOut.Rows[i]["performance_type"] = strOccCode;
                            }
                            else
                            {
                                dtOut.Rows[i]["occupation_status"] = "Not found: " + dtOut.Rows[i]["EarnCode"].ToString().Trim();
                            }
                        }
                    }
                    else if (dtOut.Columns.Contains("Position"))
                    {
                        strOccupation = GetCapsPayOccupationCode(dtOut.Rows[i]["Position"].ToString().Trim(), Convert.ToInt32(ContractId), out strOccCode, out strWCTypeCode, ref strUnionId);
                        if (String.IsNullOrEmpty(strOccupation))
                        {
                            dtOut.Rows[i]["occupation_status"] = "Not found: " + dtOut.Rows[i]["Work Type Desc"].ToString().Trim();
                        }
                        else
                        {
                            dtOut.Rows[i]["performance_type"] = strOccupation;
                        }
                    }
                    else
                    {
                        strOccupation = GetCapsPayOccupationCode(dtOut.Rows[i]["Work Type Desc"].ToString().Trim(), Convert.ToInt32(ContractId), out strOccCode, out strWCTypeCode, ref strUnionId);
                        if (String.IsNullOrEmpty(strOccupation))
                        {
                            dtOut.Rows[i]["occupation_status"] = "Not found: " + dtOut.Rows[i]["Work Type Desc"].ToString().Trim();
                        }
                        else
                        {
                            dtOut.Rows[i]["performance_type"] = strOccupation;
                        }
                    }
                    if (dtOut.Columns.Contains("worker_comp_type"))
                    {
                        dtOut.Rows[i]["worker_comp_type"] = strWCTypeCode;
                    }
                    if (dtOut.Columns.Contains("union_id"))
                    {
                        dtOut.Rows[i]["union_id"] = strUnionId;
                    }
                    else if (dtOut.Columns.Contains("union_code"))
                    {
                        dtOut.Rows[i]["union_code"] = strUnionId;
                    }
                    else if (dtOut.Columns.Contains("union"))
                    {
                        dtOut.Rows[i]["union"] = strUnionId;
                    }

                }
                else if ((dtOut.Columns.Contains("occ_code")))
                {
                    String strOccCode = String.Empty, strWCTypeCode = String.Empty, strOccupation = String.Empty, strUnionId = String.Empty; 
                    strOccCode = dtOut.Rows[i]["occ_code"].ToString();
                    dtOut.Rows[i]["performance_type"] = dtOut.Rows[i]["occ_code"];
                    if (dtOut.Columns.Contains("occ_code"))
                    {
                        strOccupation = GetCapsPayOccupationDescription(dtOut.Rows[i]["occ_code"].ToString().Trim(), Convert.ToInt32(ContractId), out strOccCode, out strWCTypeCode, out strUnionId);
                        if (String.IsNullOrEmpty(strOccupation))
                        {
                            dtOut.Rows[i]["occupation_status"] = "Occupation Code Not found: " + dtOut.Rows[i]["occ_code"].ToString().Trim();
                        }

                    }
                    if (dtOut.Columns.Contains("worker_comp_type"))
                    {
                        dtOut.Rows[i]["worker_comp_type"] = strWCTypeCode;
                    }
                    if (dtOut.Columns.Contains("union_id"))
                    {
                        dtOut.Rows[i]["union_id"] = strUnionId;
                    }
                    else if (dtOut.Columns.Contains("union_code"))
                    {
                        dtOut.Rows[i]["union_code"] = strUnionId;
                    }
                    else if (dtOut.Columns.Contains("union"))
                    {
                        dtOut.Rows[i]["union"] = strUnionId;
                    }
                }
                if (dtOut.Columns.Contains("work_zip"))
                {
                    if ((String.IsNullOrEmpty(dtOut.Rows[i]["work_zip"].ToString())) && (!String.IsNullOrEmpty(dtOut.Rows[i]["project_zip"].ToString())))
                    {
                        dtOut.Rows[i]["work_zip"] = dtOut.Rows[i]["project_zip"];
                        dtOut.Rows[i]["work_state"] = dtOut.Rows[i]["project_state"];
                    }
                }
                // System.Console.WriteLine("CPJ:(3): = {0}", dtOut.Rows[i]["idClient_prod_job_num"].ToString());
                dtOut.AcceptChanges();
            }
            dtOut.AcceptChanges();
            return dtOut;
        }


        private void SetBatchImportLevelErrors()
        {
            DataTable dtOutput = new DataTable();
            String strSQL = "SELECT idClient, Client_Name, am_customer_num FROM cl_client WHERE Deleted = 0 AND {filter} ORDER BY Client_Name; ";
            if (SchemaFormat.Equals("Column_Name_Id"))
                strSQL = "SELECT Client_Id, Client_Name, am_customer_num FROM CapsPay.cl_client WHERE Is_Deleted = 0 AND {filter} ORDER BY Client_Name; ";
            int nCapsPayUserId = GetCapsPayUserId();
            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection ReadConnection = new System.Data.SqlClient.SqlConnection();
            if (this.ReadServer.Trim().Length == 0)
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", appSettings.ReadServer).Replace("{db}", appSettings.ReadDatabase).Replace("{uid}", appSettings.ReadUserId).Replace("{pwd}", appSettings.ReadPassword);
            }
            else
            {
                ReadConnection.ConnectionString = appSettings.ReadConnectionString.Replace("{ds}", this.ReadServer.Trim()).Replace("{db}", this.ReadDatabase.Trim()).Replace("{uid}", this.ReadUserId.Trim()).Replace("{pwd}", this.ReadPassword);
            }

            ReadConnection.Open();
           System.Data.SqlClient.SqlCommand cmdRead = new System.Data.SqlClient.SqlCommand();
            cmdRead.Connection = ReadConnection;
            cmdRead.CommandText = strSQL;
            cmdRead.CommandType = CommandType.Text;
            cmdRead.Prepare();
            System.Data.SqlClient.SqlDataReader reader = cmdRead.ExecuteReader();
            // System.Console.WriteLine("connection string={0}\n", ReadConnection.ConnectionString);
            // System.Console.WriteLine("command={0}\n", cmdRead.CommandText);
            if (reader.HasRows)
            {
                BatchImportLevelErrors.Load(reader);
            }
            ReadConnection.Close();
            cmdRead.Dispose();
            ReadConnection.Dispose();
            return ;
        }

        public DataTable SetClientProductionJobNumbers(DataTable dtIn)
        {
            DataTable dtOutput = dtIn.Copy();
            String strCPJDescription = string.Empty;
            String strCPJNumber = string.Empty;
            String strClientId = string.Empty;
            String strClientColumnId = String.Empty;
            int idClient = 0, idClient_prod_job_num = 0;
            for (int i = 0; i < dtOutput.Rows.Count; i++)
            {
                strCPJDescription = dtOutput.Rows[i]["client_production_job_description"].ToString().Trim();
                if (dtOutput.Columns.Contains("idClient")) strClientColumnId = "idClient";
                else strClientColumnId = "Client_Id";
                strClientId = dtOutput.Rows[i][strClientColumnId].ToString();
                try
                {
					idClient = Convert.ToInt32(strClientId);
                }
                catch
                {
                    idClient = Convert.ToInt32(ClientId);
                }
                idClient_prod_job_num = this.Get_idClient_prod_job_num(idClient, strCPJDescription, out strCPJNumber);
                if (dtOutput.Columns.Contains("idclient_prod_job_num"))
                    dtOutput.Rows[i]["idclient_prod_job_num"] = idClient_prod_job_num;
                else
                    dtOutput.Rows[i]["client_prod_job_num_id"] = idClient_prod_job_num;
                if (idClient_prod_job_num <= 0)
                {
                    this.SaveClientProductionJobNumber(idClient, strCPJNumber, strCPJDescription);
                }
            }
            dtOutput.AcceptChanges();
            return (dtOutput);
        }

        public DataTable SetWorkDates(DataTable dtIn)
        {
            Boolean bSuccess = false;
            DataView dv = dtIn.DefaultView;
            String strWorkStartDateColumnIn = String.Empty;
            String strWorkStartDateColumnOut = String.Empty;
            String strWorkEndDateColumnOut = String.Empty;

            if(dtIn.Columns.Contains("DATE"))
            {
                dv.Sort = "SSN, DATE";
                strWorkStartDateColumnIn = "DATE";
                strWorkStartDateColumnOut = "work_start_date";
                strWorkEndDateColumnOut = "work_end_date";
            }
            else if (dtIn.Columns.Contains("Date"))
            {
                dv.Sort = "SSN, Date";
                strWorkStartDateColumnIn = "Date";
                strWorkStartDateColumnOut = "work_start_date";
                strWorkEndDateColumnOut = "work_end_date";
            }
            else 
            {
                dv.Sort = "SSN, work_start_date, work_end_date ";
                strWorkStartDateColumnIn = "work_start_date";
                strWorkStartDateColumnOut = "work_start_date";
                strWorkEndDateColumnOut = "work_end_date";
            }
            DataTable dtOut = dv.ToTable();


            String strPreviousSSN = String.Empty, strCurrentSSN = String.Empty, strWeekStartDate = String.Empty;
            String strPreviousWorkDate = String.Empty, strCurrentWorkDate = String.Empty;
            DateTime dPreviousWorkDate, dCurrentWorkDate, dWorkStartDate;

            int nSerialDateCounter = 0;
            String strStartOfWorkWeek = m_StartOfWorkWeek;

            /*  2014-08-12 original code is below
            strPreviousWorkDate = dtOut.Rows[0]["work_start_date"].ToString();
            dPreviousWorkDate = DateTime.Parse(strPreviousWorkDate);
            dWorkStartDate = DateTime.Parse(strPreviousWorkDate);
            */
            /*  2014-08-12 new code is below */
            bSuccess = DateVariantToDateTime(dtOut.Rows[0][strWorkStartDateColumnIn].ToString(), out dPreviousWorkDate, out strPreviousWorkDate);
            if (bSuccess == true)
            {
                dWorkStartDate = dPreviousWorkDate;
            }
            else
            {
                dWorkStartDate = dPreviousWorkDate;
            }

            for (int i = 0; i < dtOut.Rows.Count; i++)
            {
                strCurrentSSN = dtOut.Rows[i]["SSN"].ToString();
                strCurrentWorkDate = dtOut.Rows[i][strWorkStartDateColumnIn].ToString();
                /*  old code is below
                    dCurrentWorkDate = DateTime.Parse(strCurrentWorkDate);
                */
                bSuccess = DateVariantToDateTime(strCurrentWorkDate, out dCurrentWorkDate, out strCurrentWorkDate);
                if (!strPreviousSSN.Equals(dtOut.Rows[i]["SSN"].ToString()))
                {
                    /* 2014-08-12: old code is below
                        dWorkStartDate = DateTime.Parse(strCurrentWorkDate);
                    */
                    /* 2014-08-12: new code is below */
                    bSuccess = DateVariantToDateTime(strCurrentWorkDate, out dWorkStartDate, out strCurrentWorkDate);
                    strPreviousSSN = dtOut.Rows[i]["SSN"].ToString();
                    nSerialDateCounter = 0; // 2014-01-22
                    if (dtOut.Columns.Contains(strWorkStartDateColumnIn))
                    {
                        strWeekStartDate = GetWeekStartDate(strCurrentWorkDate, m_StartOfWorkWeek);
                    }
                }
                else if (!strPreviousWorkDate.Equals(dtOut.Rows[i][strWorkStartDateColumnIn].ToString()))
                {
                    // String strTemp = dtOut.Rows[i]["work_start_date"].ToString();
                    // dCurrentWorkDate = DateTime.Parse(strTemp);
                    Double nDateDifference = (dCurrentWorkDate - dPreviousWorkDate).TotalDays;
                    nSerialDateCounter = Convert.ToInt32((dCurrentWorkDate - dWorkStartDate).TotalDays);
                    if (nDateDifference == 0)
                    {

                    }
                    else
                    {
                        // nSerialDateCounter++;
                    }
                    if (dtOut.Columns.Contains(strWorkStartDateColumnOut))
                    {
                        // strWeekStartDate = GetWeekStartDate(dtOut.Rows[i]["work_start_date"].ToString(), m_StartOfWorkWeek);
                        strWeekStartDate = GetWeekStartDate(strCurrentWorkDate, m_StartOfWorkWeek);
                    }
                    // strPreviousWorkDate = dtOut.Rows[i]["work_start_date"].ToString();
                    // dPreviousWorkDate = DateTime.Parse(strPreviousWorkDate);
                    // nSerialDateCounter = 1; // 2014-01-22
                }
                strPreviousWorkDate = dtOut.Rows[i][strWorkStartDateColumnIn].ToString();
                /*  2014-08-12: old code is below
                    dPreviousWorkDate = DateTime.Parse(strPreviousWorkDate);
                */
                bSuccess = DateVariantToDateTime(strPreviousWorkDate, out dPreviousWorkDate, out strPreviousWorkDate);
                dtOut.Rows[i]["serial_date_counter"] = nSerialDateCounter;
                if (dtOut.Columns.Contains(strWorkStartDateColumnOut))
                {
                    String strExcelDateTime = dtOut.Rows[i][strWorkStartDateColumnIn].ToString();
                    try
                    {
                        String strConvertedDateTime = Convert.ToDateTime(strExcelDateTime).ToString("yyyy-MM-dd");
                        dtOut.Rows[i][strWorkStartDateColumnOut] = strConvertedDateTime;
                    }
                    catch (Exception ex)
                    {
                        try
                        {
                            Double nExcelDateTime = Convert.ToDouble(strExcelDateTime);
                            String strConvertedDateTime = DateTime.FromOADate(nExcelDateTime).ToString("yyyy-MM-dd");
                            dtOut.Rows[i][strWorkStartDateColumnOut] = strConvertedDateTime;
                        }
                        catch (Exception ex1)
                        {
                            System.Console.WriteLine("datetime field conversion not handled: {0}", ex1.InnerException);
                            System.Console.WriteLine("datetime field conversion not handled: {0}", ex1.Message);
                        }
                    }
                }
                if (dtOut.Columns.Contains(strWorkEndDateColumnOut))
                {
                    String strExcelDateTime = dtOut.Rows[i][strWorkEndDateColumnOut].ToString();
                    try
                    {
                        String strConvertedDateTime = Convert.ToDateTime(strExcelDateTime).ToString("yyyy-MM-dd");
                        dtOut.Rows[i][strWorkEndDateColumnOut] = strConvertedDateTime;
                    }
                    catch (Exception ex)
                    {
                        try
                        {
                            Double nExcelDateTime = Convert.ToDouble(strExcelDateTime);
                            String strConvertedDateTime = DateTime.FromOADate(nExcelDateTime).ToString("yyyy-MM-dd");
                            dtOut.Rows[i][strWorkEndDateColumnOut] = strConvertedDateTime;
                        }
                        catch (Exception ex1)
                        {
                            dtOut.Rows[i][strWorkEndDateColumnOut] = dtOut.Rows[i][strWorkStartDateColumnOut];
                            System.Console.WriteLine("datetime field conversion not handled: {0}", ex1.Message);
                        }
                    }
                }
                if ((dtOut.Columns.Contains(strWorkStartDateColumnOut)) && (dtOut.Columns.Contains("week_start_date")) && (InputFormat.Equals("LV-RIPC01-SM")))
                {
                    dtOut.Rows[i]["week_start_date"] = dtOut.Rows[i][strWorkStartDateColumnOut];
                }

            }
            dtOut.AcceptChanges();
            return (dtOut);
        }


        public int UpdateScaleRatesInStagingTables(int idInterface_batch)
        {
            int nRowsUpdated = 0;
            String o_mysql_strUpdateQuery = "UPDATE vi_interface_timecard tc " +
                        " JOIN vi_incoming_interface_alternate_scale_rates sr ON tc.ssn = sr.ssn " +
                        " SET tc.paid_rate = sr.hourly_rate " +
                        " WHERE idInterface_batch=@idInterface_batch ";
            String strUpdateQuery = "UPDATE vi_interface_timecard  " +
                        " SET vi_interface_timecard.paid_rate = sr.hourly_rate " +
                        " FROM vi_interface_timecard " +
                        " JOIN vi_incoming_interface_alternate_scale_rates sr ON vi_interface_timecard.ssn = sr.ssn " +
                        " WHERE idInterface_batch=@idInterface_batch ";

            if (SchemaFormat.Equals("Column_Name_Id"))
                strUpdateQuery = "UPDATE CapsPay.vi_interface_timecard  " +
                        " SET vi_interface_timecard.paid_rate = sr.hourly_rate " +
                        " FROM CapsPay.vi_interface_timecard " +
                        " JOIN CapsPay.vi_incoming_interface_alternate_scale_rates sr ON vi_interface_timecard.ssn = sr.ssn " +
                        " WHERE Interface_batch_Id=@idInterface_batch ";

            CAPSCSVInterface.Properties.Settings appSettings = new CAPSCSVInterface.Properties.Settings();
            System.Data.SqlClient.SqlConnection WriteConnection = new System.Data.SqlClient.SqlConnection();
            if (WriteServer.Trim().Length == 0)
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", appSettings.WriteServer).Replace("{db}", appSettings.WriteDatabase).Replace("{uid}", appSettings.WriteUserId).Replace("{pwd}", appSettings.WritePassword);
            }
            else
            {
                WriteConnection.ConnectionString = appSettings.WriteConnectionString.Replace("{ds}", this.WriteServer.Trim()).Replace("{db}", this.WriteDatabase.Trim()).Replace("{uid}", this.WriteUserId).Replace("{pwd}", this.WritePassword);
            }
            WriteConnection.Open();
            if (WriteConnection.State == ConnectionState.Open)
            {
               System.Data.SqlClient.SqlCommand cmdWrite = new System.Data.SqlClient.SqlCommand();
                cmdWrite.CommandText = strUpdateQuery;
                cmdWrite.Connection = WriteConnection;
                cmdWrite.Parameters.Add("@idInterface_batch", System.Data.SqlDbType.Int).Value = idInterface_batch;
                cmdWrite.Prepare();
                nRowsUpdated = cmdWrite.ExecuteNonQuery();
                cmdWrite.Connection.Close();
                WriteConnection.Close();
            }

            return nRowsUpdated;
        }


    public int ProcessBarryFialk()
    {
                                    // 2013-10-29
                                 //   CVenueInterface cvi = new CVenueInterface();
                                   // cvi.WriteDatabase = this.cmbCPDatabaseList.Text;
                                   // cvi.WriteServer = this.cmbCPServerList.Text;
                                   // Interface.Properties.Settings appSettings = new Interface.Properties.Settings();
                                    //cvi.WriteUserId = appSettings.WriteUserId;
                                    //cvi.WritePassword = appSettings.WritePassword;

                                    // 2013-08-06: adding new columns to detail record
                                    //dt.Columns.Add("scale_rate", Type.GetType("System.Int32"));
                                   // dt.Columns.Add("nunits", Type.GetType("System.Decimal"));
                                    //dt.Columns.Add("pay_period", Type.GetType("System.String"));
                                    //dt.Columns.Add("idContract", Type.GetType("System.Int32"));
                                    //dt.Columns.Add("idClient", Type.GetType("System.Int32"));
                                    //dt.Columns.Add("Client_Name", Type.GetType("System.String"));
                                    //dt.Columns.Add("idProject", Type.GetType("System.Int32"));
                                    //dt.Columns.Add("contract_name", Type.GetType("System.String"));
                                    //dt.Columns.Add("Proj_Name", Type.GetType("System.String"));
                                    // 2013-10-30: add union_id
                                    //dt.Columns.Add("union_id", Type.GetType("System.String"));
                                    //dt.Columns.Add("earnings_code", Type.GetType("System.String"));
                                    //dt.Columns.Add("performance_type", Type.GetType("System.String"));
                                    //dt.Columns.Add("worker_comp_type", Type.GetType("System.String"));
                                    //dt.Columns.Add("Description", Type.GetType("System.String"));
                                    //dt.Columns.Add("FileName", Type.GetType("System.String"));
                                    //dt.Columns.Add("home_address_1", Type.GetType("System.String"));
                                    //dt.Columns.Add("home_address_2", Type.GetType("System.String"));
                                    //dt.Columns.Add("home_city", Type.GetType("System.String"));
                                    //dt.Columns.Add("home_state", Type.GetType("System.String"));
                                    //dt.Columns.Add("home_zip", Type.GetType("System.String"));
                                    //dt.Columns.Add("home_country", Type.GetType("System.String"));
                                    //dt.Columns.Add("project_city", Type.GetType("System.String"));
                                    //dt.Columns.Add("project_state", Type.GetType("System.String"));
                                    //dt.Columns.Add("project_zip", Type.GetType("System.String"));
                                    //dt.Columns.Add("project_country", Type.GetType("System.String"));
                                    //dt.Columns.Add("employee_status", Type.GetType("System.String"));
                                    //dt.Columns.Add("project_location_status", Type.GetType("System.String"));
                                    //dt.Columns.Add("occupation_status", Type.GetType("System.String"));

                                    // 2013-10-29: adding new columns to detail record
                                    //dt.Columns.Add("WorkState", System.Type.GetType("System.String"));
                                    //dt.Columns.Add("WorkCity", System.Type.GetType("System.String"));
                                    //dt.Columns.Add("WorkZip", System.Type.GetType("System.String"));

                                    //dt.Columns.Add("work_start_date", Type.GetType("System.String"));
                                    //dt.Columns.Add("cost_code", Type.GetType("System.String"));
                                    //dt.Columns.Add("first_name", Type.GetType("System.String"));
                                    //dt.Columns.Add("last_name", Type.GetType("System.String"));
                                    //dt.Columns.Add("middle_initial", Type.GetType("System.String"));
                                    //dt.Columns.Add("employee_type", Type.GetType("System.String"));
                                    //dt.Columns.Add("SSN", Type.GetType("System.String"));
                                    //dt.Columns.Add("corp_name", Type.GetType("System.String"));
                                    //dt.Columns.Add("corp_fed_id", Type.GetType("System.String"));
                                    //dt.Columns.Add("phone1", Type.GetType("System.String"));
                                    //dt.Columns.Add("gender", Type.GetType("System.String"));
                                    //dt.Columns.Add("ethnicity", Type.GetType("System.String"));
                                    //dt.Columns.Add("occ_code_in", Type.GetType("System.String"));
                                    //dt.Columns.Add("flag", Type.GetType("System.String"));
                                    //dt.Columns.Add("am_contract_type", Type.GetType("System.String"));

                                    //DataGridViewSelectedRowCollection rows = this.dgvContractList.SelectedRows;
                                    

                                    //tring ClientId = rows[0].Cells["idClient"].Value.ToString();
                                    //String ProjectId = rows[0].Cells["idProject"].Value.ToString();
                                    //String ProjectName = rows[0].Cells["Proj_Name"].Value.ToString();
                                    //String ClientName = rows[0].Cells["Client_Name"].Value.ToString();
                                    //String ContractId = String.Empty;
                                    //String ContractName = String.Empty;

                                    String strOccCode = String.Empty;
                                    String strWCTypeCode = String.Empty;
                                    String strWCClassCode = String.Empty;
                                    String ideor_loan_out_corp = String.Empty;
                                    //if (rows[0].Cells["idContract"].Value != null)
                                    //    ContractId = rows[0].Cells["idContract"].Value.ToString();
                                    //if (rows[0].Cells["Contract_Name"].Value != null)
                                    //    ContractName = rows[0].Cells["Contract_Name"].Value.ToString();

                                    //DataGridViewSelectedRowCollection rLocations = this.dgvProjectLocations.SelectedRows;
                                    //String strLocationStreet = String.Empty;
                                    //String strLocationCity = String.Empty;
                                    //String strLocationState = String.Empty;
                                    //String strLocationZip = String.Empty;
                                    //String strLocationCountry = String.Empty;
                                    //String strLocationLocalTaxCode = String.Empty;
                                    //String strLocationName = String.Empty;
                                    //String strLocationCode = String.Empty;
                                    //if (rLocations.Count > 0)
                                    //{
                                    //    strLocationStreet = rLocations[0].Cells["address_1"].Value.ToString();
                                    //    strLocationCity = rLocations[0].Cells["city"].Value.ToString();
                                    //    strLocationState = rLocations[0].Cells["state"].Value.ToString();
                                    //    strLocationZip = rLocations[0].Cells["zip"].Value.ToString();
                                    //    strLocationCountry = rLocations[0].Cells["country"].Value.ToString();
                                    //    strLocationLocalTaxCode = rLocations[0].Cells["loc_local_tax_code"].Value.ToString();
                                    //    strLocationName = rLocations[0].Cells["loc_name"].Value.ToString();
                                    //    strLocationCode = rLocations[0].Cells["loc_code"].Value.ToString();
                                    //}
                                    
                                    DataTable dtInitial = TimeCards.Copy();
                                    DataTable dtNew = new DataTable();
                                    DataTable dtOriginal = new DataTable();

                                    // 2013-10-28: remove empty rows
                                    // System.Console.WriteLine("rows before {0}", dt.Rows.Count);

                                    dtNew = new DataTable();
                                    dtNew = dtInitial.Clone();
                                    dtNew.TableName = "Timecards";


                                    for (int i = 0; i < dtNew.Rows.Count; i++)
                                    {
                                        //dt.Rows[i]["pay_period"] = this.comboBox4.Text.Trim();
                                        dtNew.Rows[i]["pay_period"] = "WK";
                                        dtNew.Rows[i]["idContract"] = ContractId;
                                        dtNew.Rows[i]["idClient"] = ClientId;
                                        dtNew.Rows[i]["Client_Name"] = ClientName;
                                        dtNew.Rows[i]["idProject"] = ProjectId;
                                        dtNew.Rows[i]["contract_name"] = ContractName;
                                        dtNew.Rows[i]["Proj_Name"] = ProjectName;
                                        dtNew.Rows[i]["earnings_code"] = "10";
                                        // dt.Rows[i]["earnings_code"] = strLocationStreet;
                                        dtNew.Rows[i]["project_city"] = "";// strLocationCity;
                                        dtNew.Rows[i]["project_state"] = "";// strLocationState;
                                        dtNew.Rows[i]["project_zip"] = "";// strLocationZip;
                                        dtNew.Rows[i]["project_country"] = "";// strLocationCountry;
                                        dtNew.Rows[i]["FileName"] = this.TimecardImportFileName;
                                        dtNew.Rows[i]["WorkCity"] = "";// strLocationCity;
                                        dtNew.Rows[i]["WorkState"] = "";// strLocationState;
                                        dtNew.Rows[i]["WorkZip"] = "";// strLocationZip;

                                        // dt.Rows[i]["earnings_code"] = strLocationLocalTaxCode;
                                        // dt.Rows[i]["earnings_code"] = strLocationName;
                                        // dt.Rows[i]["earnings_code"] = strLocationCode;

                                    }
                                    dtNew.AcceptChanges();


                                    dtOriginal = new DataTable();
                                    dtOriginal = dtNew.Copy();
                                    dtOriginal.TableName = "Timecards";
                                    String idContract = "0";
                                    DataTable dtFialkContracts = new DataTable();


                                    dtFialkContracts = GetBarryFialkContractTypes();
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
                                    // dgvOriginal.DataSource = dtOriginal;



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
                                        dtCostCodes.Rows[i]["Project City"] = "";// strLocationCity;
                                        dtCostCodes.Rows[i]["Project State"] = "";// strLocationState;
                                        dtCostCodes.Rows[i]["Project Zip"] = "";// strLocationZip;

                                    }

                                    dtCostCodes.AcceptChanges();
                                    System.Console.WriteLine("all cost codes rows={0}", dtCostCodes.Rows.Count);
                                    DataTable distinctTable = dtCostCodes.DefaultView.ToTable(true);
                                    //dgvCostCodes.DataSource = distinctTable;
                                    // dgvCostCodes.DataSource = dtCostCodes;
                                    System.Console.WriteLine("distinct cost codes rows={0}", distinctTable.Rows.Count);

                                    BarryFialkCostcode bfcc = new BarryFialkCostcode();
                                    bfcc.CostCodeInputTable = distinctTable;
                                    // bfcc.TheParentForm = this;
                                    // bfcc.ProjectLocationsInputTable = (DataTable) dgvProjectLocations.DataSource;
                                    bfcc.Show();
                                    return 0;


        }
    }
}
