import fitz
from fastapi import FastAPI, UploadFile, File
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI()

# =========================
# 🌐 CORS (IMPORTANTE pro Flutter)
# =========================
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# =========================
# 🧠 CLEAN TEXT (ROBUSTO REAL)
# =========================
def clean_text(text: str) -> str:
    if not text:
        return ""

    return (
        text.replace("\x00", " ")
        .replace("\r", " ")
        .replace("\n", " ")
        .replace("\t", " ")
        .strip()
    )


# =========================
# 📄 PDF ENGINE PRO LEVEL (FINAL)
# =========================
def extract_text_from_pdf(pdf_bytes: bytes):
    doc = None

    try:
        doc = fitz.open(stream=pdf_bytes, filetype="pdf")

        pages = []
        full_text = []
        blocks = []

        for i, page in enumerate(doc):
            text = page.get_text("text")

            if not text:
                text = ""

            text = clean_text(text)
            text = " ".join(text.split())  # normalização final

            # 🔥 blocos IMERSIVOS (frases reais)
            page_blocks = [
                b.strip()
                for b in text.split(".")
                if len(b.strip()) > 25
            ]

            pages.append({
                "page": i + 1,
                "text": text,
                "chars": len(text),
                "blocks": page_blocks
            })

            if text:
                full_text.append(text)

            blocks.extend(page_blocks)

        final_text = " ".join(full_text).strip()

        words = final_text.split() if final_text else []

        return {
            # 🔥 CORE TEXT
            "text": final_text,

            # 🔥 SPEECH ENGINE (word-by-word)
            "words": words,

            # 🔥 IMMERSIVE ENGINE (sentence blocks)
            "blocks": blocks,

            # 📄 META
            "pages": pages,
            "total_pages": len(pages),
            "total_chars": len(final_text),
            "reading_blocks": len(blocks),
            "word_count": len(words)
        }

    except Exception as e:
        return {
            "text": "",
            "words": [],
            "blocks": [],
            "pages": [],
            "error": str(e),
            "total_pages": 0,
            "total_chars": 0,
            "reading_blocks": 0,
            "word_count": 0
        }

    finally:
        if doc:
            doc.close()


# =========================
# 🚀 ENDPOINT FINAL PRO
# =========================
@app.post("/extract-pdf")
async def extract_pdf(file: UploadFile = File(...)):
    pdf_bytes = await file.read()
    return extract_text_from_pdf(pdf_bytes)