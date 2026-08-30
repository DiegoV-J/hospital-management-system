# OpenMetadata Synchronization Engine & Governance Architecture

This repository contains a Bidirectional Synchronization Engine developed in Python (utilizing SQLAlchemy), architected specifically to integrate a relational governance database (SQL Server) with the OpenMetadata (OMD) platform.

---

## Project Structure
* **`src/`**: Contains the core source code and service layers for the synchronization engine.
* **`database/`**: Includes DDL and DML scripts required for the provisioning and configuration of the SQL Server database environment.
* **`data/`**: Designated directory for staging files and synthetic test data sets.

---

## System Requirements
* Docker and Docker Compose environment.
* Configured access to a Microsoft SQL Server instance.
* An active and accessible OpenMetadata instance.

---

## Setup and Execution Guidelines

1. **Environment Configuration:**
   Duplicate the provided `.env.example` file and rename it to `.env`:
   ```bash
   cp .env.example .env
   ```
   Populate the `.env` file with the required environmental variables and credentials. *(Security Note: Ensure the populated `.env` file is never committed to version control).*

2. **Containerized Execution:**
   Deploy the synchronization engine utilizing Docker Compose:
   ```bash
   docker-compose up -d --build
   ```

Upon initialization, the engine will automatically commence continuous, background `PULL` and `PUSH` operations to maintain synchronization between the SQL Server instance and OpenMetadata.

---

# Motor de Sincronización OpenMetadata y Arquitectura de Gobernanza

Este repositorio contiene un Motor de Sincronización Bidireccional desarrollado en Python (utilizando SQLAlchemy), diseñado específicamente para integrar una base de datos relacional de gobernanza (SQL Server) con la plataforma OpenMetadata (OMD).

---

## Estructura del Proyecto
* **`src/`**: Contiene el código fuente principal y las capas de servicio del motor de sincronización.
* **`database/`**: Incluye scripts DDL y DML requeridos para el aprovisionamiento y configuración del entorno de base de datos SQL Server.
* **`data/`**: Directorio designado para archivos de staging y conjuntos de datos de prueba sintéticos.

---

## Requisitos del Sistema
* Entorno Docker y Docker Compose.
* Acceso configurado a una instancia de Microsoft SQL Server.
* Una instancia de OpenMetadata activa y accesible.

---

## Guías de Configuración y Ejecución

1. **Configuración del Entorno:**
   Duplique el archivo `.env.example` provisto y renómbrelo a `.env`:
   ```bash
   cp .env.example .env
   ```
   Complete el archivo `.env` con las variables de entorno y credenciales requeridas. *(Nota de Seguridad: Asegúrese de que el archivo `.env` configurado nunca sea subido al control de versiones).*

2. **Ejecución Contenerizada:**
   Despliegue el motor de sincronización utilizando Docker Compose:
   ```bash
   docker-compose up -d --build
   ```

Tras la inicialización, el motor comenzará automáticamente operaciones continuas en segundo plano de `PULL` y `PUSH` para mantener la sincronización entre la instancia de SQL Server y OpenMetadata.
