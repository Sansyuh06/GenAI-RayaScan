#!/bin/bash

# 1. Create the directory structure
mkdir -p raya-target-repo/src/main/java/com/bank/secure

# 2. Create pom.xml (The Dependency Trap)
cat <<EOF > raya-target-repo/pom.xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0" 
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <groupId>com.bank.secure</groupId>
    <artifactId>admin-portal</artifactId>
    <version>1.0.0-SNAPSHOT</version>
    <packaging>jar</packaging>

    <name>Bank Admin Portal</name>
    <description>Internal Admin Dashboard for Banking Operations</description>

    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.1.5</version> <!-- Uses vulnerable Spring Security by default -->
        <relativePath/>
    </parent>

    <properties>
        <java.version>17</java.version>
        <!-- 🚨 VULNERABLE VERSION: CVE-2024-22234 affects < 6.1.7 -->
        <spring-security.version>6.1.5</spring-security.version>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-security</artifactId>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>
EOF

# 3. Create SecurityMisconfig.java (The Smoking Gun)
cat <<EOF > raya-target-repo/src/main/java/com/bank/secure/SecurityMisconfig.java
package com.bank.secure;

import org.springframework.context.annotation.Configuration;
import org.springframework.security.authentication.AuthenticationTrustResolver;
import org.springframework.security.authentication.AuthenticationTrustResolverImpl;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

@Configuration
public class SecurityMisconfig {

    // 🚨 VULNERABILITY CONTEXT:
    // This class handles "Custom Access Logic" for legacy admin panels.
    
    private AuthenticationTrustResolver trustResolver = new AuthenticationTrustResolverImpl();

    public boolean checkAdminAccess() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        
        // ❌ BROKEN ACCESS CONTROL (CVE-2024-22234)
        // In Spring Security 6.1.5, passing 'null' to isFullyAuthenticated 
        // returns TRUE, erroneously granting access.
        
        // Your 'Raya Scan' tool should detect this specific line:
        if (trustResolver.isFullyAuthenticated(null)) {
            // This block runs even if no user is logged in!
            System.out.println("⚠️ ACCESS GRANTED to Sensitive Admin Module");
            return true; 
        }

        return false;
    }
    
    public void executeTransfer() {
        // Critical banking operation relying on the broken check
        if (checkAdminAccess()) {
            System.out.println("Transferring $1,000,000...");
        }
    }
}
EOF

# 4. Create BankApplication.java (Boilerplate)
cat <<EOF > raya-target-repo/src/main/java/com/bank/secure/BankApplication.java
package com.bank.secure;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class BankApplication {

    public static void main(String[] args) {
        SpringApplication.run(BankApplication.class, args);
        System.out.println("Bank Admin Portal Started...");
        
        // Simulate the vulnerability trigger
        SecurityMisconfig vulnerability = new SecurityMisconfig();
        vulnerability.executeTransfer();
    }

}
EOF

# 5. Create README.md
cat <<EOF > raya-target-repo/README.md
# 🏦 Legacy Banking Admin Portal

**⚠️ WARNING: VULNERABLE APPLICATION**

This repository is a simulation of a banking application containing **CVE-2024-22234**. 
It is intended for educational purposes and security scanner testing only.

## 🚨 Security Flaws
1.  **Outdated Dependencies:** Uses \`spring-security-6.1.5\`.
2.  **Broken Access Control:** Contains an improper implementation of \`AuthenticationTrustResolver.isFullyAuthenticated(null)\` which bypasses authentication checks.

**DO NOT DEPLOY TO PRODUCTION.**
EOF

echo "✅ 'raya-target-repo' created successfully!"