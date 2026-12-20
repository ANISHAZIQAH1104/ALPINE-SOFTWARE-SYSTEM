package model;

public class CompanyPackage {
    private String companyPackageID;
    private String compAcc;
    private String accUsername;
    private String startDate;
    private String expiryDate;
    private int qty;
    private String packageID;
    private String compID;
    private String packageName;
    private String compName;

    public CompanyPackage() {}

    public String getCompanyPackageID() { return companyPackageID; }
    public void setCompanyPackageID(String companyPackageID) { this.companyPackageID = companyPackageID; }

    public String getCompAcc() { return compAcc; }
    public void setCompAcc(String compAcc) { this.compAcc = compAcc; }

    public String getAccUsername() { return accUsername; }
    public void setAccUsername(String accUsername) { this.accUsername = accUsername; }

    public String getStartDate() { return startDate; }
    public void setStartDate(String startDate) { this.startDate = startDate; }

    public String getExpiryDate() { return expiryDate; }
    public void setExpiryDate(String expiryDate) { this.expiryDate = expiryDate; }

    public int getQty() { return qty; }
    public void setQty(int qty) { this.qty = qty; }

    public String getPackageID() { return packageID; }
    public void setPackageID(String packageID) { this.packageID = packageID; }

    public String getCompID() { return compID; }
    public void setCompID(String compID) { this.compID = compID; }

    public String getPackageName() { return packageName; }
    public void setPackageName(String packageName) { this.packageName = packageName; }

    public String getCompName() { return compName; }
    public void setCompName(String compName) { this.compName = compName; }
}