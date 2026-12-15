# MedSearch – Medical Information Retrieval System

## 1. Project Title
**MedSearch – Medical Information Retrieval System**

## 2. Student Names
1. شذى محمد شوقي
2. سهيلة خالد ذكي أحمد
3. سلسبيل مدحت رمضان أحمد
4. زينب مصطفى فيض الله عبد الرحمن
5. أحمد كامل رمضان

## 3. Project Description
MedSearch is a medical information retrieval system that helps users search for medical information from a collection of medical web pages.

The system provides three search approaches: Keyword Search, Semantic Search, and Hybrid Search. It aims to improve the retrieval of relevant medical information and make searching easier for users.

## 4. Technologies and Tools Used
- Python
- Streamlit
- Pandas
- NumPy
- NLTK
- Scikit-learn
- Sentence Transformers
- ChromaDB
- BeautifulSoup

## 5. Main Features
- **Keyword Search:** Uses TF-IDF and Cosine Similarity to retrieve relevant documents.
- **Semantic Search:** Uses Sentence Transformers to understand the meaning of queries.
- **Hybrid Search:** Combines keyword-based and semantic search results.
- **Medical Results:** Displays document titles, snippets, relevance scores, and source links.
- **Text Preprocessing:** Includes lowercase conversion, stop words removal, and lemmatization.
- **Search Evaluation:** Uses Precision@5, Recall@5, MAP, and MRR.

## 6. How to Run the Project

1. Install Python.
2. Install the required libraries:

```bash
pip install -r requirements.txt
```

3. Run the application:

```bash
streamlit run app.py
```

4. Open the local URL provided by Streamlit in your browser.

## 7. Important Note
MedSearch is an information retrieval system for educational purposes. It helps users find medical information but does not provide medical diagnosis or treatment advice.
